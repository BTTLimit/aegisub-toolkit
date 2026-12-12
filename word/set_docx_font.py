"""把文档里「切大纲级别用」的样式和「█正文」的字体统一改成指定中文字体。

目标样式（按样式名匹配，不依赖 styleId）：
  █正文、█正文 字符
  heading 1..9（标题 1..9）
  标题 1 字符 .. 标题 9 字符
只改 rFonts（ascii/hAnsi/eastAsia/cs），保留字号、加粗、段落设置等其它格式。
"""
import sys
import zipfile
from pathlib import Path

from lxml import etree

W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
FONT = "汇文港黑 编辑框"

TARGET_NAMES = (
    ["█正文", "█正文 字符"]
    + [f"heading {n}" for n in range(1, 10)]
    + [f"标题 {n} 字符" for n in range(1, 10)]
)


def q(tag: str) -> str:
    return f"{{{W}}}{tag}"


def local_name(el) -> str:
    return etree.QName(el).localname


def ensure_rpr(style):
    rpr = style.find(q("rPr"))
    if rpr is not None:
        return rpr
    rpr = etree.Element(q("rPr"))
    ppr = style.find(q("pPr"))
    if ppr is not None:
        ppr.addnext(rpr)
    else:
        style.append(rpr)
    return rpr


def ensure_rfonts(rpr):
    fonts = rpr.find(q("rFonts"))
    if fonts is None:
        fonts = etree.Element(q("rFonts"))
        rstyle = rpr.find(q("rStyle"))
        if rstyle is not None:
            rstyle.addnext(fonts)
        else:
            rpr.insert(0, fonts)
    return fonts


def set_font(style) -> None:
    fonts = ensure_rfonts(ensure_rpr(style))
    for attr in ("asciiTheme", "hAnsiTheme", "eastAsiaTheme", "cstheme"):
        if q(attr) in fonts.attrib:
            del fonts.attrib[q(attr)]
    for attr in ("ascii", "hAnsi", "eastAsia", "cs"):
        fonts.set(q(attr), FONT)


def main(src: str, dst: str) -> None:
    src_path, dst_path = Path(src), Path(dst)
    with zipfile.ZipFile(src_path) as zin:
        items = [(info, zin.read(info.filename)) for info in zin.infolist()]

    styles_name = "word/styles.xml"
    raw = next(data for info, data in items if info.filename == styles_name)
    root = etree.fromstring(raw)

    touched = []
    for style in root.findall(q("style")):
        name_el = style.find(q("name"))
        if name_el is None:
            continue
        name = name_el.get(q("val"))
        if name in TARGET_NAMES:
            set_font(style)
            touched.append(name)

    missing = [n for n in TARGET_NAMES if n not in touched]
    out = etree.tostring(root, xml_declaration=True, encoding="UTF-8", standalone=True)

    with zipfile.ZipFile(dst_path, "w", zipfile.ZIP_DEFLATED) as zout:
        for info, data in items:
            zout.writestr(info, out if info.filename == styles_name else data)

    print("改字体：" + "、".join(touched))
    if missing:
        print("未找到：" + "、".join(missing))
    print(f"输出：{dst_path}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("用法: set_docx_font.py <src.docx> <dst.docx>")
        raise SystemExit(2)
    main(sys.argv[1], sys.argv[2])
