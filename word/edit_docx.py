"""把文档里的「标题 1~9」样式改成与「█正文」一致（只保留大纲级别）。

原样式带主题字体/主题色/大字号，Alt+→/← 切级别时外观会跟着变。
改法：把 heading N 的 basedOn 指向 █正文，移除自身 pPr/rPr 覆盖，
只留 outlineLvl；配套的「标题 N 字符」也一并去格式化。

按样式名匹配，不依赖 styleId（Word 在不同文档里会给同一批样式分配不同 id）。
"""
import sys
import zipfile
from pathlib import Path

from lxml import etree

W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
BODY_NAME = "█正文"
BODY_CHAR_NAME = "█正文 字符"


def q(tag: str) -> str:
    return f"{{{W}}}{tag}"


def local(el) -> str:
    return etree.QName(el).localname


def style_name(style) -> str:
    name_el = style.find(q("name"))
    return name_el.get(q("val")) if name_el is not None else ""


def build_style(template, children, style_type, style_id):
    """按 OOXML 规定的子元素顺序重建 style 元素。"""
    new = etree.Element(q("style"), nsmap=template.nsmap)
    new.set(q("type"), style_type)
    new.set(q("styleId"), style_id)
    for child in children:
        new.append(child)
    return new


def main(src: str, dst: str) -> None:
    src_path, dst_path = Path(src), Path(dst)
    with zipfile.ZipFile(src_path) as zin:
        items = [(info, zin.read(info.filename)) for info in zin.infolist()]

    styles_name = "word/styles.xml"
    root = etree.fromstring(next(data for info, data in items if info.filename == styles_name))

    all_styles = root.findall(q("style"))
    by_name = {}
    for style in all_styles:
        by_name.setdefault(style_name(style), style)

    body = by_name.get(BODY_NAME)
    body_char = by_name.get(BODY_CHAR_NAME)
    if body is None:
        print(f"[错误] 文档里没有「{BODY_NAME}」样式，先确认样式名。")
        raise SystemExit(1)
    body_id = body.get(q("styleId"))
    body_char_id = body_char.get(q("styleId")) if body_char is not None else body_id

    changed, missing = [], []
    for level in range(1, 10):
        paragraph_style = by_name.get(f"heading {level}")
        if paragraph_style is None:
            missing.append(f"heading {level}")
        else:
            keep = {}
            for child in paragraph_style:
                tag = local(child)
                if tag in {"name", "link", "uiPriority", "qFormat", "unhideWhenUsed"}:
                    keep.setdefault(tag, child)
            children = [keep["name"]]
            based = etree.Element(q("basedOn")); based.set(q("val"), body_id); children.append(based)
            nxt = etree.Element(q("next")); nxt.set(q("val"), body_id); children.append(nxt)
            for tag in ("link", "uiPriority", "unhideWhenUsed", "qFormat"):
                if tag in keep:
                    children.append(keep[tag])
            ppr = etree.Element(q("pPr"))
            lvl = etree.SubElement(ppr, q("outlineLvl"))
            lvl.set(q("val"), str(level - 1))
            children.append(ppr)
            new_style = build_style(paragraph_style, children, "paragraph",
                                    paragraph_style.get(q("styleId")))
            paragraph_style.getparent().replace(paragraph_style, new_style)
            changed.append(f"heading {level}")

        char_style = by_name.get(f"标题 {level} 字符")
        if char_style is None:
            missing.append(f"标题 {level} 字符")
        else:
            keep = {}
            for child in char_style:
                tag = local(child)
                if tag in {"name", "link", "uiPriority"}:
                    keep.setdefault(tag, child)
            children = [keep["name"]]
            based = etree.Element(q("basedOn")); based.set(q("val"), body_char_id); children.append(based)
            for tag in ("link", "uiPriority"):
                if tag in keep:
                    children.append(keep[tag])
            new_style = build_style(char_style, children, "character",
                                    char_style.get(q("styleId")))
            char_style.getparent().replace(char_style, new_style)
            changed.append(f"标题 {level} 字符")

    out = etree.tostring(root, xml_declaration=True, encoding="UTF-8", standalone=True)
    with zipfile.ZipFile(dst_path, "w", zipfile.ZIP_DEFLATED) as zout:
        for info, data in items:
            zout.writestr(info, out if info.filename == styles_name else data)

    print("改写：" + "、".join(changed))
    if missing:
        print("未找到：" + "、".join(missing))
    print(f"输出：{dst_path}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("用法: edit_docx.py <src.docx> <dst.docx>")
        raise SystemExit(2)
    main(sys.argv[1], sys.argv[2])
