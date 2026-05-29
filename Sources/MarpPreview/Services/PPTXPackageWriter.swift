import Foundation

enum PPTXPackageWriter {
    static func write(deck: MarpDeck, to root: URL) throws {
        try createDirectories(root)
        try writeContentTypes(deck: deck, root: root)
        try writeRootRels(root: root)
        try writePresentation(deck: deck, root: root)
        try writePresentationRels(deck: deck, root: root)
        try writeTheme(root: root)
        try writeMasters(root: root)
        try writeLayouts(root: root)

        for slide in deck.slides {
            try writeSlide(slide, theme: deck.theme, root: root)
            try writeSlideRels(slide, root: root)
        }
    }

    private static func createDirectories(_ root: URL) throws {
        let paths = [
            "_rels",
            "docProps",
            "ppt",
            "ppt/_rels",
            "ppt/slides",
            "ppt/slides/_rels",
            "ppt/slideLayouts",
            "ppt/slideLayouts/_rels",
            "ppt/slideMasters",
            "ppt/slideMasters/_rels",
            "ppt/theme"
        ]

        for path in paths {
            try FileManager.default.createDirectory(at: root.appendingPathComponent(path, isDirectory: true), withIntermediateDirectories: true)
        }
    }

    private static func writeContentTypes(deck: MarpDeck, root: URL) throws {
        let slideOverrides = deck.slides.map {
            """
            <Override PartName="/ppt/slides/slide\($0.index + 1).xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slide+xml"/>
            """
        }.joined()

        let xml = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
          <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
          <Default Extension="xml" ContentType="application/xml"/>
          <Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>
          <Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideMaster+xml"/>
          <Override PartName="/ppt/slideLayouts/slideLayout1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>
          <Override PartName="/ppt/theme/theme1.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>
          \(slideOverrides)
        </Types>
        """
        try write(xml, to: root.appendingPathComponent("[Content_Types].xml"))
    }

    private static func writeRootRels(root: URL) throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
          <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="ppt/presentation.xml"/>
        </Relationships>
        """
        try write(xml, to: root.appendingPathComponent("_rels/.rels"))
    }

    private static func writePresentation(deck: MarpDeck, root: URL) throws {
        let slideIds = deck.slides.map {
            """
            <p:sldId id="\(256 + $0.index)" r:id="rId\($0.index + 2)"/>
            """
        }.joined()

        let xml = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <p:presentation xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
          <p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rId1"/></p:sldMasterIdLst>
          <p:sldIdLst>\(slideIds)</p:sldIdLst>
          <p:sldSz cx="12192000" cy="6858000" type="wide"/>
          <p:notesSz cx="6858000" cy="9144000"/>
        </p:presentation>
        """
        try write(xml, to: root.appendingPathComponent("ppt/presentation.xml"))
    }

    private static func writePresentationRels(deck: MarpDeck, root: URL) throws {
        let slideRels = deck.slides.map {
            """
            <Relationship Id="rId\($0.index + 2)" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide" Target="slides/slide\($0.index + 1).xml"/>
            """
        }.joined()

        let xml = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
          <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="slideMasters/slideMaster1.xml"/>
          \(slideRels)
        </Relationships>
        """
        try write(xml, to: root.appendingPathComponent("ppt/_rels/presentation.xml.rels"))
    }

    private static func writeTheme(root: URL) throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <a:theme xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" name="Marp Preview">
          <a:themeElements>
            <a:clrScheme name="Marp Preview"><a:dk1><a:srgbClr val="202124"/></a:dk1><a:lt1><a:srgbClr val="FFFFFF"/></a:lt1><a:dk2><a:srgbClr val="202124"/></a:dk2><a:lt2><a:srgbClr val="F7F7F4"/></a:lt2><a:accent1><a:srgbClr val="2F6F73"/></a:accent1><a:accent2><a:srgbClr val="2E78B7"/></a:accent2><a:accent3><a:srgbClr val="F0C95C"/></a:accent3><a:accent4><a:srgbClr val="666666"/></a:accent4><a:accent5><a:srgbClr val="999999"/></a:accent5><a:accent6><a:srgbClr val="CCCCCC"/></a:accent6><a:hlink><a:srgbClr val="2E78B7"/></a:hlink><a:folHlink><a:srgbClr val="2F6F73"/></a:folHlink></a:clrScheme>
            <a:fontScheme name="Marp Preview"><a:majorFont><a:latin typeface="Aptos Display"/></a:majorFont><a:minorFont><a:latin typeface="Aptos"/></a:minorFont></a:fontScheme>
            <a:fmtScheme name="Marp Preview"><a:fillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:fillStyleLst><a:lnStyleLst><a:ln w="6350"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln></a:lnStyleLst><a:effectStyleLst><a:effectStyle><a:effectLst/></a:effectStyle></a:effectStyleLst><a:bgFillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:bgFillStyleLst></a:fmtScheme>
          </a:themeElements>
        </a:theme>
        """
        try write(xml, to: root.appendingPathComponent("ppt/theme/theme1.xml"))
    }

    private static func writeMasters(root: URL) throws {
        let master = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <p:sldMaster xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
          <p:cSld><p:bg><p:bgPr><a:solidFill><a:schemeClr val="bg1"/></a:solidFill></p:bgPr></p:bg><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/></p:spTree></p:cSld>
          <p:sldLayoutIdLst><p:sldLayoutId id="2147483649" r:id="rId1"/></p:sldLayoutIdLst>
          <p:txStyles><p:titleStyle/><p:bodyStyle/><p:otherStyle/></p:txStyles>
        </p:sldMaster>
        """
        try write(master, to: root.appendingPathComponent("ppt/slideMasters/slideMaster1.xml"))

        let rels = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
          <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>
          <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="../theme/theme1.xml"/>
        </Relationships>
        """
        try write(rels, to: root.appendingPathComponent("ppt/slideMasters/_rels/slideMaster1.xml.rels"))
    }

    private static func writeLayouts(root: URL) throws {
        let layout = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <p:sldLayout xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" type="blank" preserve="1">
          <p:cSld name="Blank"><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/></p:spTree></p:cSld>
        </p:sldLayout>
        """
        try write(layout, to: root.appendingPathComponent("ppt/slideLayouts/slideLayout1.xml"))

        let rels = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
          <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="../slideMasters/slideMaster1.xml"/>
        </Relationships>
        """
        try write(rels, to: root.appendingPathComponent("ppt/slideLayouts/_rels/slideLayout1.xml.rels"))
    }

    private static func writeSlide(_ slide: MarpSlide, theme: MarpTheme, root: URL) throws {
        let bg = hexWithoutHash(theme.backgroundColor)
        let fg = hexWithoutHash(theme.foregroundColor)
        let accent = hexWithoutHash(theme.accentColor)
        let body = slide.plainText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && !$0.hasPrefix("#") }
            .joined(separator: "\n")
            .xmlEscaped
            .replacingOccurrences(of: "\n", with: "&#xA;")

        let xml = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
          <p:cSld>
            <p:bg><p:bgPr><a:solidFill><a:srgbClr val="\(bg)"/></a:solidFill></p:bgPr></p:bg>
            <p:spTree>
              <p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/>
              \(shape(id: 2, name: "Title", x: 780000, y: 640000, cx: 10660000, cy: 900000, text: slide.title.xmlEscaped, color: accent, size: 4200, bold: true))
              \(shape(id: 3, name: "Body", x: 820000, y: 1800000, cx: 10580000, cy: 4100000, text: body, color: fg, size: 2400, bold: false))
            </p:spTree>
          </p:cSld>
          <p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>
        </p:sld>
        """
        try write(xml, to: root.appendingPathComponent("ppt/slides/slide\(slide.index + 1).xml"))
    }

    private static func shape(id: Int, name: String, x: Int, y: Int, cx: Int, cy: Int, text: String, color: String, size: Int, bold: Bool) -> String {
        """
        <p:sp>
          <p:nvSpPr><p:cNvPr id="\(id)" name="\(name)"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>
          <p:spPr><a:xfrm><a:off x="\(x)" y="\(y)"/><a:ext cx="\(cx)" cy="\(cy)"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:noFill/><a:ln><a:noFill/></a:ln></p:spPr>
          <p:txBody><a:bodyPr wrap="square"/><a:lstStyle/><a:p><a:r><a:rPr lang="ja-JP" sz="\(size)"\(bold ? " b=\"1\"" : "")><a:solidFill><a:srgbClr val="\(color)"/></a:solidFill></a:rPr><a:t>\(text)</a:t></a:r><a:endParaRPr lang="ja-JP" sz="\(size)"/></a:p></p:txBody>
        </p:sp>
        """
    }

    private static func writeSlideRels(_ slide: MarpSlide, root: URL) throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
          <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>
        </Relationships>
        """
        try write(xml, to: root.appendingPathComponent("ppt/slides/_rels/slide\(slide.index + 1).xml.rels"))
    }

    private static func hexWithoutHash(_ hex: String) -> String {
        hex.replacingOccurrences(of: "#", with: "").uppercased()
    }

    private static func write(_ xml: String, to url: URL) throws {
        try xml.write(to: url, atomically: true, encoding: .utf8)
    }
}
