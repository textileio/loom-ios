import UIKit
import Foundation

extension String {

  var dateFromISO8601: Date? {
    return Date.Formatter.iso8601.date(from: self)
  }

  func trim() -> String {
    return self.trimmingCharacters(in: NSCharacterSet.whitespaces)
  }

  subscript(i: Int) -> String {
    guard i >= 0 && i < characters.count else { return "" }
    return String(self[index(startIndex, offsetBy: i)])
  }

  subscript(range: Range<Int>) -> String {
    let lowerIndex = index(startIndex, offsetBy: max(0,range.lowerBound), limitedBy: endIndex) ?? endIndex
    return substring(with: lowerIndex..<(index(lowerIndex, offsetBy: range.upperBound - range.lowerBound, limitedBy: endIndex) ?? endIndex))
  }

  subscript(range: ClosedRange<Int>) -> String {
    let lowerIndex = index(startIndex, offsetBy: max(0,range.lowerBound), limitedBy: endIndex) ?? endIndex
    return substring(with: lowerIndex..<(index(lowerIndex, offsetBy: range.upperBound - range.lowerBound + 1, limitedBy: endIndex) ?? endIndex))
  }

  func capitalizingFirstLetter() -> String {
    let first = String(characters.prefix(1)).capitalized
    let other = String(characters.dropFirst())
    return first + other
  }

  mutating func capitalizeFirstLetter() {
    self = self.capitalizingFirstLetter()
  }
  
  var urlEscaped: String {
    return self.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed)!
  }
  
  var utf8Encoded: Data {
    return self.data(using: .utf8)!
  }
}

extension UIColor {

  convenience init(_ hex: Int) {
    let components = (
      R: CGFloat((hex >> 16) & 0xff) / 255,
      G: CGFloat((hex >> 08) & 0xff) / 255,
      B: CGFloat((hex >> 00) & 0xff) / 255)
    self.init(red: components.R, green: components.G, blue: components.B, alpha: 1)
  }

  convenience init(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) {
    self.init(red: r/255, green: g/255, blue: b/255, alpha: 1)
  }

}

extension UIView {

  func rotate(by angle: CGFloat) {
    let radians = angle / 180.0 * CGFloat(Double.pi)
    let rotation = self.transform.rotated(by: radians)
    self.transform = rotation
  }

}

extension UIViewController {

  func alert(_ title: String, _ message: String = "") {
    let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
    let oKAction = UIAlertAction(title: "OK", style: .default, handler: nil)
    alertController.addAction(oKAction)
    self.present(alertController, animated: true, completion: nil)
  }

}

extension UIImageView {

  func setResizedImage(withImage: UIImage) {
    let width = withImage.size.width
    let height = withImage.size.height
    var scaleFactor: CGFloat

    if width > height {
      scaleFactor = self.frame.size.height / height
    } else {
      scaleFactor = self.frame.size.width / width
    }

    UIGraphicsBeginImageContextWithOptions(CGSize(width: width * scaleFactor, height: height * scaleFactor), false, 0.0)
    withImage.draw(in: CGRect(x: 0, y: 0, width: width * scaleFactor, height: height * scaleFactor))
    let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()

    self.image = resizedImage
  }

}

extension UIImage {

  var rounded: UIImage? {
    let imageView = UIImageView(image: self)
    imageView.layer.cornerRadius = min(size.height/4, size.width/4)
    imageView.layer.masksToBounds = true
    UIGraphicsBeginImageContextWithOptions(imageView.bounds.size, false, scale)
    guard let context = UIGraphicsGetCurrentContext() else { return nil }
    imageView.layer.render(in: context)
    let result = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()
    return result
  }

  var circle: UIImage? {
    let square = CGSize(width: min(size.width, size.height), height: min(size.width, size.height))
    let imageView = UIImageView(frame: CGRect(origin: .zero, size: square))
    imageView.contentMode = .scaleAspectFill
    imageView.image = self
    imageView.layer.cornerRadius = square.width/2
    imageView.layer.masksToBounds = true
    UIGraphicsBeginImageContextWithOptions(imageView.bounds.size, false, scale)
    guard let context = UIGraphicsGetCurrentContext() else { return nil }
    imageView.layer.render(in: context)
    let result = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()
    return result
  }

  func resized(to: CGSize) -> UIImage {
    let newRect = CGRect(x: 0, y: 0, width: to.width, height: to.height).integral
    let imageRef = self.cgImage
    UIGraphicsBeginImageContextWithOptions(to, false, 0)
    let context = UIGraphicsGetCurrentContext()!
    context.interpolationQuality = CGInterpolationQuality.high
    let flipVertical = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: to.height)
    context.concatenate(flipVertical)
    context.draw(imageRef!, in: newRect)
    let newImageRef = context.makeImage()! as CGImage
    let newImage = UIImage(cgImage: newImageRef)
    UIGraphicsEndImageContext()
    return newImage
  }

}
