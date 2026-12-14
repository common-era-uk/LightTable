import SwiftUI
import AppKit

struct AboutView: View {
    private enum Section: String, CaseIterable {
        case gettingStarted = "Getting Started"
        case details = "Details"
        case exporting = "Exporting"
    }

    @State private var selectedSection: Section = .gettingStarted
    @State private var hoveredSection: Section?
    @State private var showChangelog = false
    @State private var changelogText = ""

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private let intro = "LightTable is a visual tool for working with folders of images. Use it to edit, sequence, re-order, make moodboards or just to compare images and play. Start by opening a folder full of images (low res is best). LightTable will create a canvas — saved as a visible .lt file right in that folder — with all images laid out in a grid. Alternatively, open an empty folder and drag images onto the canvas – they will be automatically copied to the folder as well. From here you can move, resize, preview, crop and delete images."

    private let gettingStartedLeft: [(title: String, detail: String)] = [
        ("Open a folder", "Choose a folder full of images, or drag one onto the LightTable Dock icon. If the folder already has a canvas (a .lt file), it opens automatically — or you'll be asked to name a new one, or pick between several if there's more than one. When you drag images onto your LightTable, they're automatically copied into the folder."),
        ("Pan the canvas", "Scroll or swipe with two fingers on the trackpad. You can also hold Space and click-drag anywhere on the canvas to pan it the same way."),
        ("Zoom in / out", "Hold ⌘ and scroll, or use the + / − buttons in the toolbar."),
        ("Move an image", "Click and drag it. Drag on empty canvas to select multiple. With one or more selected, the arrow keys nudge them by 1pt — hold Shift for 10pt."),
        ("Resize an image", "Drag a corner handle — the aspect ratio stays locked. With multiple images selected, hold ⌘ while dragging a handle to scale all of them together, by the same amount."),
        ("Undo", "Press ⌘Z to undo your last change — move, resize, crop, delete, rename, and more — up to 10 steps back. Undoing a delete restores the file from Trash."),
    ]

    private let gettingStartedRight: [(title: String, detail: String)] = [
        ("Preview an image", "Select a single image and press Space to see it large, like Quick Look. While previewing, the left/right arrow keys step to the next or previous image in canvas reading order, and up/down jump a row, landing on whichever image is closest horizontally. Press Space or Escape again, or click, to close it."),
        ("Auto-translate to pages", "Lay your images out freely, grouping the ones that belong together, then select them all and right-click > Auto-Translate to Pages… (or View > Auto-Translate to Pages…). Images that sit close together share a page, and pages follow reading order — top row first, left to right. Choose the page size, margins, the gap between images on a page, and how close counts as \"together\". The canvas switches to Fixed board size; undo puts everything back."),
        ("Layout templates", "The sidebar (View > Show Sidebar, ⌃⌘S) holds ready-made page layouts. Click a page (or anything on it) to make it the active art board — or just scroll it into view — and click a template to rearrange that page's images into it. A template never adds or removes images: if the page has the wrong number, you're told how many it needs. Half and full bleed spaces crop the image to fill, centred; the others show the whole image. Title asks for the photographer's name; Closing goes on a page with no images. Templates are designed for 1920 × 1080 pages and will offer to switch every page to that size."),
        ("Art boards panel", "View > Show Art Boards Panel (⌃⌘B), or the toolbar button, shows a thumbnail of every art board down the right of the window. Drag its left edge to widen it and the thumbnails sit side by side. Click a thumbnail to jump to that board, drag thumbnails to reorder the boards, or drag images from the canvas onto a thumbnail to move them to that board. The + under the last thumbnail adds a new board at the end."),
        ("Active art board", "Click an art board, anything on it, or its thumbnail in the Art Boards panel to make it the active board — it gets a blue outline and its number turns blue. Paste, new text and layout templates go to the active board."),
        ("Rename an image", "Right-click an image and choose Rename… to change its file name. The extension stays as it is, and the card keeps its place on the canvas. To rename many images in sequence instead, use File > Bulk Rename…."),
        ("Duplicate an image", "Select one or more images and click the toolbar's Duplicate button (or Edit > Duplicate, ⌘D). Each copy is added right next to the original, named with a \"-copy\" suffix — handy for trying a few different crops of the same image."),
        ("Crop an image", "Double-click it to crop right on the canvas — drag its box to change what's visible, and move or resize the photo inside it (kept in proportion), then click elsewhere to apply. For a fixed aspect ratio, or to write a cropped copy of the file, select it and click the toolbar's Crop button (or Edit > Crop) instead: \"Apply\" saves the crop on the canvas without touching the file, \"Apply & Export\" also writes a cropped copy into the canvas folder, named with a \"-crop\" suffix, and \"Apply & Replace\" switches the card to a new, permanently-cropped file and removes the original from the canvas — it stays on disk but won't come back on its own; drag it in from Finder if you want it again."),
        ("Delete an image", "Select it and press Delete (or Edit > Remove from Canvas) to take it off the canvas without touching the file — it won't be re-added automatically; drag it back onto the canvas to bring it back. Use ⌘-Delete or Edit > Delete from Folder instead to also move the file to Trash."),
    ]

    private let detailsTips: [(title: String, detail: String)] = [
        ("Show filenames", "Toggle the \"Filenames\" button in the toolbar to show or hide each image's filename underneath it."),
        ("Art boards", "A canvas can hold multiple art boards, stacked vertically, each with its own images and layout. Click the \"+\" below the last board to add another. Right-click a board's background for \"Move to…\" (move it to a new position) or \"Delete Art Board\" (files stay in the folder, same as Remove from Canvas). Drag a card past a board's edge and it lands on whichever board it's now over."),
        ("Board size", "Use the toolbar's Board Size… button (or File > Set Art Board Size…) to choose Auto — each board sizes itself to fit its own content — or Fixed, where every board shares one size (inches, cm, or pixels, with presets like US Letter, A4, Instagram Post, and HD) and never resizes itself."),
        ("Board colour", "Click the palette icon in the toolbar to set the default background colour for boards that don't have their own. Right-click a board's background and choose \"Board Colour…\" to set just that one board — it's remembered per folder and used when exporting too."),
        ("Text fields & text boxes", "Add one with the toolbar's Add Text Field / Add Text Box buttons (also in the Edit menu, at the bottom). Double-click a text item to type directly into it on the canvas, styled live — a floating panel opens alongside it for typeface, size, Bold/Italic, colour, alignment, letter spacing, and line height. A field doesn't wrap (only an explicit Return breaks a line); a box wraps to its width like a paragraph. Click elsewhere, or press Escape, to finish editing. Drag to move or resize it freely, like reshaping a box — hold ⌘ or ⌥ while resizing instead to scale the text proportionally, font size included."),
        ("Shadows", "Use View > Turn Shadows On/Off to switch image drop shadows, and View > Shadow Settings… to adjust their distance, angle, blur, and opacity. This applies across the whole app, not just one folder."),
        ("Large preview background", "Use View > Large Preview Background Settings… to set the colour and opacity behind a large image preview, plus whether its filename label shows and what colour it is."),
        ("Guides", "Drag in from the top or left edge to place a guide line. Click one to select it (Delete removes it), or drag it to reposition — drag it back to the edge to remove it. Images snap to guides (and to their board's own edges) when moved or resized nearby. Toggle the \"Guides\" toolbar button (or View > Toggle Guides) to hide them and their ruler strips; change their colour with View > Change Guide Colour, or remove them all at once with View > Clear All Guides."),
        ("Smart guides", "While dragging an image or text item (or a selection of several, moved as one), pink dashed lines appear when an edge or centre lines up with another item on the same board, and green ones when it lines up with the board's own horizontal or vertical centre — both snap the drag into place, like PowerPoint or Keynote's alignment guides. Small double-headed arrows appear too when the gap either side of it matches — evenly spacing it between two neighbours (the board's own edge counts as a neighbour here too, so an item can space itself evenly between the board margin and the next item), or continuing an already-even row or column — and starting a new row below an evenly-spaced one matches the gap between the two too, so the vertical gap ends up the same as the horizontal one. Resizing a single image the normal way (no ⌥) works the same way against other items' edges, so it's easy to match another card's edge or size. Turn this off with View > Turn Smart Guides Off."),
        ("Canvas files (.lt)", "Each folder can hold one or more .lt canvas files — visible, double-clickable documents storing your layout, crops, and guides. Use File > Save As… to save a copy of the current canvas under a new name in the same folder, handy for trying a different sequence or arrangement of the same images without disturbing the original."),
        ("Layer images", "Select one or more images and use Edit > Bring Forward / Send Backward (⌘] / ⌘[) to move them one step, or Bring to Front / Send to Back (⇧⌘] / ⇧⌘[) to move them all the way. Right-click a card for the same options, plus Crop, Duplicate, and Remove/Delete."),
        ("Create Grid", "Select two or more images and click the toolbar's Create Grid button (or View > Create Grid…) to arrange them into a clean grid. Set the spacing between images in points or as a percentage. By default, images already in a rough row stay together and rows only merge or split where the canvas width requires it, with every image resized to a shared height. Switch to \"Max Per Row\" or \"Max Per Column\" instead to force an exact count along one axis — the other axis simply grows to fit, and a count that doesn't divide evenly just leaves a shorter last row or column."),
        ("Replace an image", "Drag a file from Finder directly onto an existing image card to replace its content, keeping the same position and size (crop is reset). The card highlights while a file is dragged over it. Dropping several files onto empty canvas at once cascades them instead of stacking them on top of each other."),
        ("Cut, copy & paste", "⌘X/⌘C/⌘V now work on the canvas selection, not just inside text fields. Copy duplicates the selected images and text; Cut moves them, ready to paste elsewhere — even onto a different art board or into a different open canvas."),
        ("Straight-line drag", "Hold ⇧ while dragging an image or text item to restrict its movement to a straight horizontal or vertical line."),
        ("Overset text", "A text field or text box whose content no longer fits its frame shows a small red \"…\" badge over its bottom-right corner."),
    ]

    private let exportingTips: [(title: String, detail: String)] = [
        ("Rename images", "Use the rename panel (toolbar, or File > Bulk Rename…) to number files in their canvas reading order. \"Copy and Rename in a Different Folder…\" instead copies the files with their new names into a folder you choose, leaving the originals untouched."),
        ("Refresh", "Use the Refresh button in the toolbar to re-read the folder and re-flow every image into a fresh grid, resizing the canvas to fit — handy after deleting several images to regroup what's left."),
        ("Export", "Use \"Save Visible Area\" or \"Save Whole Canvas\" to export a flattened image. Choose PNG or JPEG with the format control in the save panel."),
        ("Export as PDF", "Use File > Export as PDF… to choose which art boards to include and a resolution (dpi); each becomes one page, in order."),
        ("Package a canvas", "Use File > Package… to bundle the current canvas and images into a single .zip for sharing."),
    ]

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 96, height: 96)
                Text("LightTable")
                    .font(.title.bold())
                Text("Version \(version)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Text("Created by Kevin Moore")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        showChangelog.toggle()
                    }
                } label: {
                    Text("View Changelog")
                        .font(.caption)
                        .underline()
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            Divider()

            HStack(alignment: .top, spacing: 28) {
                sidebar
                    .frame(width: 150, alignment: .leading)

                ScrollView {
                    Group {
                        if showChangelog {
                            changelogContent
                        } else {
                            sectionContent
                        }
                    }
                    .id(showChangelog ? "changelog" : selectedSection.rawValue)
                    .transition(.opacity)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                }
                .frame(height: contentHeight)
            }
        }
        .padding(28)
        .frame(width: 820)
        .onAppear(perform: loadChangelog)
    }

    /// Fixed so switching sections or opening the changelog never resizes
    /// the window — the content area scrolls internally instead of the
    /// whole window growing/shrinking to fit whatever's currently showing.
    private let contentHeight: CGFloat = 420

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Section.allCases, id: \.self) { section in
                let isActive = !showChangelog && selectedSection == section
                let isHighlighted = isActive || hoveredSection == section
                Text(section.rawValue)
                    .font(.system(size: 15, weight: isActive ? .bold : .regular))
                    .foregroundStyle(isHighlighted ? Color.primary : Color.secondary)
                    .contentShape(Rectangle())
                    .onHover { hovering in hoveredSection = hovering ? section : nil }
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            selectedSection = section
                            showChangelog = false
                        }
                    }
            }
        }
    }

    @ViewBuilder
    private var sectionContent: some View {
        switch selectedSection {
        case .gettingStarted:
            VStack(alignment: .leading, spacing: 16) {
                Text(intro)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(gettingStartedLeft, id: \.title) { tip($0.title, $0.detail) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(gettingStartedRight, id: \.title) { tip($0.title, $0.detail) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        case .details:
            VStack(alignment: .leading, spacing: 10) {
                ForEach(detailsTips, id: \.title) { tip($0.title, $0.detail) }
            }
        case .exporting:
            VStack(alignment: .leading, spacing: 10) {
                ForEach(exportingTips, id: \.title) { tip($0.title, $0.detail) }
            }
        }
    }

    private var changelogContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(parsedChangelog.enumerated()), id: \.offset) { _, line in
                changelogLine(line)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private enum ChangelogLine {
        case heading(String)
        case version(String)
        case bullet(String)
        case text(String)
    }

    private var parsedChangelog: [ChangelogLine] {
        changelogText
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { line in
                if line.hasPrefix("## ") { return .version(String(line.dropFirst(3))) }
                if line.hasPrefix("# ") { return .heading(String(line.dropFirst(2))) }
                if line.hasPrefix("- ") { return .bullet(String(line.dropFirst(2))) }
                return .text(line)
            }
    }

    @ViewBuilder
    private func changelogLine(_ line: ChangelogLine) -> some View {
        switch line {
        case .heading(let text):
            Text(text)
                .font(.title3.bold())
                .padding(.top, 4)
        case .version(let text):
            Text(text)
                .font(.headline)
                .padding(.top, 10)
        case .bullet(let text):
            HStack(alignment: .top, spacing: 6) {
                Text("•")
                Text(text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        case .text(let text):
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private func loadChangelog() {
        guard let url = Bundle.main.url(forResource: "CHANGELOG", withExtension: "md"),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            changelogText = "Changelog unavailable."
            return
        }
        changelogText = text
    }

    private func tip(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline.bold())
            Text(detail)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
