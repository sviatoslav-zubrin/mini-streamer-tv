import CoreGraphics
import Foundation
import ImageIO
import Testing

/// PNG data for a solid-color image of the given pixel size.
func makePNGData(width: Int, height: Int) throws -> Data {
  let context = try #require(
    CGContext(
      data: nil,
      width: width,
      height: height,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )
  )
  context.setFillColor(CGColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1))
  context.fill(CGRect(x: 0, y: 0, width: width, height: height))
  let image = try #require(context.makeImage())

  let data = NSMutableData()
  let destination = try #require(
    CGImageDestinationCreateWithData(data as CFMutableData, "public.png" as CFString, 1, nil)
  )
  CGImageDestinationAddImage(destination, image, nil)
  try #require(CGImageDestinationFinalize(destination))
  return data as Data
}
