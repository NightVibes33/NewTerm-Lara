//
//  UIColorAdditions.swift
//  Alderis
//
//  Created by Ryan Nair on 10/5/20.
//  Copyright © 2020 HASHBANG Productions. All rights reserved.
//

import UIKit

/// ColorPropertyListValue is a protocol representing types that can be passed to the\
/// `UIColor.init(propertyListValue:)` initialiser. `String` and `Array` both conform to this type.
///
/// - see: `UIColor.init(propertyListValue:)`
public protocol ColorPropertyListValue {}

/// A string can represent a `ColorPropertyListValue`.
///
/// - see: `UIColor.init(propertyListValue:)`
extension String: ColorPropertyListValue {}

/// An array of integers can represent a `ColorPropertyListValue`.
///
/// - see: `UIColor.init(propertyListValue:)`
extension Array: ColorPropertyListValue where Element: FixedWidthInteger {}

/// Alderis provides extensions to `UIColor` for the purpose of serializing and deserializing colors
/// into representations that can be stored in property lists, JSON, and similar formats.
public extension UIColor {

	/// Initializes and returns a color object using data from the specified object.
	///
	/// The value is expected to be one of:
	///
	/// * An array of 3 or 4 integer RGB or RGBA color components, with values between 0 and 255 (e.g.
	///   `[ 218, 192, 222 ]`)
	/// * A CSS-style hex string, with an optional alpha component (e.g. `#DAC0DE` or `#DACODE55`)
	/// * A short CSS-style hex string, with an optional alpha component (e.g. `#DC0` or `#DC05`)
	///
	/// Use `-[UIColor initWithHbcp_propertyListValue:]` to access this method from Objective-C.
	///
	/// - parameter value: The object to retrieve data from. See the discussion for the supported object
	/// types.
	/// - returns: An initialized color object, or nil if the value does not conform to the expected
	/// type. The color information represented by this object is in the device RGB colorspace.
	/// - see: `propertyListValue`
	@nonobjc convenience init?(propertyListValue: ColorPropertyListValue?) {
		if let array = propertyListValue as? [Int] {
			guard (array.count == 3 || array.count == 4), array.allSatisfy({ (0...255).contains($0) }) else { return nil }
			self.init(red: CGFloat(array[0]) / 255, green: CGFloat(array[1]) / 255,
								blue: CGFloat(array[2]) / 255, alpha: array.count == 4 ? CGFloat(array[3]) / 255 : 1)
			return
		}
		guard let string = propertyListValue as? String else { return nil }
		let parts = string.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
		guard let first = parts.first, first.hasPrefix("#") else { return nil }
		var hex = String(first.dropFirst())
		guard [3, 4, 6, 8].contains(hex.utf8.count), hex.utf8.allSatisfy({ (48...57).contains($0) || (65...70).contains($0) || (97...102).contains($0) }) else { return nil }
		let hasAlpha = hex.utf8.count == 4 || hex.utf8.count == 8
		if hex.utf8.count <= 4 { hex = hex.reduce(into: "") { $0.append($1); $0.append($1) } }
		guard let packed = UInt64(hex, radix: 16) else { return nil }
		var alpha: CGFloat = 1
		if hasAlpha {
			guard parts.count == 1 else { return nil }
			alpha = CGFloat(packed & 255) / 255
		} else if parts.count == 2 {
			guard let value = Double(parts[1]), value.isFinite, (0...1).contains(value) else { return nil }
			alpha = CGFloat(value)
		}
		let rgb = hasAlpha ? packed >> 8 : packed
		self.init(red: CGFloat((rgb >> 16) & 255) / 255,
							green: CGFloat((rgb >> 8) & 255) / 255,
							blue: CGFloat(rgb & 255) / 255, alpha: alpha)
	}

}
