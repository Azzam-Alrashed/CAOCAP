//
//  DotGridView.swift
//  caocap
//
//  CAOCAP's dotted background. Like Freeform's, it redraws for the
//  current zoom, so dots stay the same size on screen and fade out
//  when you zoom far out.
//

import UIKit

final class DotGridView: UIView {

    /// Distance between dots, in canvas points.
    let spacing: CGFloat = 24

    /// Size of a dot on screen, in points, at any zoom.
    let dotSize: CGFloat = 2.5

    /// How far the canvas is zoomed in (1 = normal).
    private var zoom: CGFloat = 1

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isUserInteractionEnabled = false  // touches go to the canvas, not the dots
    }

    required init?(coder: NSCoder) {
        fatalError("Not used")
    }

    /// Called every time the canvas scrolls or zooms.
    func follow(visibleFrame: CGRect, zoom: CGFloat) {
        self.zoom = zoom
        frame = visibleFrame  // cover only the part you can see
        contentScaleFactor = traitCollection.displayScale * zoom  // stay sharp when zoomed in
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        // Fade out as dots crowd together: gone when they're 12 points
        // apart on screen, fully visible at 20 points apart.
        let gapOnScreen = spacing * zoom
        let opacity = min(max((gapOnScreen - 12) / 8, 0), 1)
        guard opacity > 0, let context = UIGraphicsGetCurrentContext() else { return }

        // This view is scaled with the canvas, so divide by zoom
        // to keep the dot the same size on screen.
        let size = dotSize / zoom

        // Choose the color once; every dot below is filled with it.
        context.setFillColor(UIColor.systemGray3.withAlphaComponent(opacity).cgColor)

        // Walk the grid over the visible area. Positions are in canvas
        // points; subtracting frame.origin turns them into this view's own.
        var x = (frame.minX / spacing).rounded(.down) * spacing
        while x <= frame.maxX {
            var y = (frame.minY / spacing).rounded(.down) * spacing
            while y <= frame.maxY {
                // Fill each dot right away. Building one big shape out of
                // thousands of dots and filling it once is much slower to draw.
                context.fillEllipse(in: CGRect(x: x - frame.minX - size / 2,
                                               y: y - frame.minY - size / 2,
                                               width: size, height: size))
                y += spacing
            }
            x += spacing
        }
    }
}
