// Copyright 2026 M34D - William Mead
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
// 	http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

//
//  DolibarrStockMovement.swift
//  SwiftDolibarr
//
//  Created by William Mead on 21/10/2025.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr stock movement object.
///
/// Maps to the Dolibarr `/stockmovements` REST API endpoint. Records
/// a quantity change for a product in a specific warehouse.
///
/// ## Overview
///
/// Each movement links a ``productId`` to a ``warehouseId`` with an optional
/// ``quantity``, ``label``, and ``inventoryCode``. Supports both Dolibarr
/// v23+ and earlier field naming conventions.
///
/// - Note: Requires the **Stock** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrWarehouse``
/// - SeeAlso: ``DolibarrProduct``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrStockMovement: Equatable, Hashable, Codable, DolibarrObject {

	// MARK: - Properties

	// Required

	public var id: String
	public var productId: String
	public var warehouseId: String

	// Optional

	public var arrayOptions: [String: MultiType]?
	public var originId: String?
	public var originType: String?
	public var quantity: String?
	public var typeCode: String?
	public var label: String?
	public var price: String?
	public var inventoryCode: String?
	public var dateModify: Int?
	public var userAuthorId: String?
	public var tms: Int?

	/// Lot or serial number of the product
	///
	/// - Mapped Dolibarr property: **batch**, sent as **batch** (v23+) and **lot** (< v23)
	public var batch: String?

	/// Sell-by date of the lot (Unix timestamp)
	///
	/// Sent as a day, in the current time zone.
	///
	/// - Mapped Dolibarr property: **sellby**, sent as **sellBy** (v23+) and **dlc** (< v23)
	public var sellBy: Int?

	/// Eat-by date of the lot (Unix timestamp)
	///
	/// Sent as a day, in the current time zone.
	///
	/// - Mapped Dolibarr property: **eatby**, sent as **eatBy** (v23+) and **dluo** (< v23)
	public var eatBy: Int?

	// Computed

	/// Stock movement date
	///
	/// Dolibarr uses the current date and time when it isn't set on creation. When set, only
	/// the day is sent, in the current time zone: the API doesn't accept a time.
	///
	/// - Mapped Dolibarr property: **datem**
	public var dateModified: Date? {
		guard let dateModify else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dateModify))
	}

	/// Sell-by date of the lot
	public var sellByDate: Date? {
		guard let sellBy, sellBy > 0 else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(sellBy))
	}

	/// Eat-by date of the lot
	public var eatByDate: Date? {
		guard let eatBy, eatBy > 0 else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(eatBy))
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case id
		case arrayOptions = "array_options"
		case productId = "product_id"
		case warehouseId = "warehouse_id"
		case originId = "origin_id"
		case originType = "origin_type"
		case quantity = "qty"
		case typeCode = "type"
		case label // Dolibarr compatibility => v23
		case price
		case inventoryCode = "inventorycode" // Dolibarr compatibility < v23
		case movementCode = "movementcode" // Dolibarr compatibility => v23
		case movementLabel = "movementlabel" // Dolibarr compatibility < v23
		case dateModify = "datem"
		case userAuthorId = "fk_user_author"
		case tms
		case batch
		case sellBy = "sellby"
		case eatBy = "eatby"
	}

	/// Keys `POST /stockmovements` reads under another name than the one it returns
	enum WriteCodingKeys: String, CodingKey {
		case sellBy // Dolibarr compatibility => v23
		case eatBy // Dolibarr compatibility => v23
		case lot // Dolibarr compatibility < v23
		case legacySellBy = "dlc" // Dolibarr compatibility < v23
		case legacyEatBy = "dluo" // Dolibarr compatibility < v23
	}

	// MARK: - Inits

	public init(
		id: String = "",
		arrayOptions: [String: MultiType]? = nil,
		productId: String = "",
		warehouseId: String = "",
		originId: String? = nil,
		originType: String? = nil,
		quantity: String? = nil,
		typeCode: String? = nil,
		label: String? = nil,
		price: String? = nil,
		inventoryCode: String? = nil,
		dateModify: Int? = nil,
		userAuthorId: String? = nil,
		tms: Int? = nil,
		batch: String? = nil,
		sellBy: Int? = nil,
		eatBy: Int? = nil
	) {
		self.id = id
		self.arrayOptions = arrayOptions
		self.productId = productId
		self.warehouseId = warehouseId
		self.originId = originId
		self.originType = originType
		self.quantity = quantity
		self.typeCode = typeCode
		self.label = label
		self.price = price
		self.inventoryCode = inventoryCode
		self.dateModify = dateModify
		self.userAuthorId = userAuthorId
		self.tms = tms
		self.batch = batch
		self.sellBy = sellBy
		self.eatBy = eatBy
	}

	public init(from decoder: any Decoder) throws {
		do {
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.id = try container.decode(String.self, forKey: .id)
			if let dictArrayOptions = try? container.decode([String: MultiType].self, forKey: .arrayOptions) {
				self.arrayOptions = dictArrayOptions
			} else {
				self.arrayOptions = nil
			}
			self.productId = try container.decode(String.self, forKey: .productId)
			self.warehouseId = try container.decode(String.self, forKey: .warehouseId)
			self.originId = try container.decodeIfPresent(String.self, forKey: .originId)
			self.originType = try container.decodeIfPresent(String.self, forKey: .originType)
			self.quantity = try container.decodeIfPresent(String.self, forKey: .quantity)
			self.typeCode = try container.decodeIfPresent(String.self, forKey: .typeCode)
			self.label = try container.decodeIfPresent(String.self, forKey: .label)
			self.price = try container.decodeIfPresent(String.self, forKey: .price)
			if let invCode = try container.decodeIfPresent(String.self, forKey: .movementCode) { // Dolibarr compatibility => v23
				self.inventoryCode = invCode
			} else {
				// Dolibarr compatibility < v23
				self.inventoryCode = try container.decodeIfPresent(String.self, forKey: .inventoryCode)
			}
			self.dateModify = try container.decodeIfPresent(Int.self, forKey: .dateModify)
			self.userAuthorId = try container.decodeIfPresent(String.self, forKey: .userAuthorId)
			self.tms = try container.decodeIfPresent(Int.self, forKey: .tms)
			self.batch = try container.decodeNonEmptyStringIfPresent(forKey: .batch)
			self.sellBy = try container.decodeTimestampIfPresent(forKey: .sellBy)
			self.eatBy = try container.decodeTimestampIfPresent(forKey: .eatBy)
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decoded", category: .api)
#endif
		} catch let error as DecodingError {
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logDecodingError(error, decodeContext: "\(Self.self).init")
#endif
			throw error
		} catch {
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logErrorWithSignal(error, context: "\(Self.self).init", category: .api)
#endif
			throw error
		}
	}

	public init(copying source: DolibarrStockMovement) {
		self.id = source.id
		self.arrayOptions = source.arrayOptions
		self.productId = source.productId
		self.warehouseId = source.warehouseId
		self.originId = source.originId
		self.originType = source.originType
		self.quantity = source.quantity
		self.typeCode = source.typeCode
		self.label = source.label
		self.price = source.price
		self.inventoryCode = source.inventoryCode
		self.dateModify = source.dateModify
		self.userAuthorId = source.userAuthorId
		self.tms = source.tms
		self.batch = source.batch
		self.sellBy = source.sellBy
		self.eatBy = source.eatBy
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrStockMovement) {
		self.id = source.id
		self.arrayOptions = source.arrayOptions
		self.productId = source.productId
		self.warehouseId = source.warehouseId
		self.originId = source.originId
		self.originType = source.originType
		self.quantity = source.quantity
		self.typeCode = source.typeCode
		self.label = source.label
		self.price = source.price
		self.inventoryCode = source.inventoryCode
		self.dateModify = source.dateModify
		self.userAuthorId = source.userAuthorId
		self.tms = source.tms
		self.batch = source.batch
		self.sellBy = source.sellBy
		self.eatBy = source.eatBy
	}

	// MARK: - Protocol methods

	public func hash(into hasher: inout Hasher) {
		hasher.combine(id)
		hasher.combine(productId)
		hasher.combine(warehouseId)
		hasher.combine(optional: arrayOptions)
		hasher.combine(optional: originId)
		hasher.combine(optional: originType)
		hasher.combine(optional: quantity)
		hasher.combine(optional: typeCode)
		hasher.combine(optional: label)
		hasher.combine(optional: price)
		hasher.combine(optional: inventoryCode)
		hasher.combine(optional: dateModify)
		hasher.combine(optional: userAuthorId)
		hasher.combine(optional: tms)
		hasher.combine(optional: batch)
		hasher.combine(optional: sellBy)
		hasher.combine(optional: eatBy)
	}

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotEmpty(id, forKey: .id)
		try container.encodeIfNotEmpty(productId, forKey: .productId)
		try container.encodeIfNotEmpty(warehouseId, forKey: .warehouseId)
		try container.encodeIfPresent(arrayOptions, forKey: .arrayOptions)
		try container.encodeIfPresentAndNotEmpty(quantity, forKey: .quantity)
		try container.encodeIfPresentAndNotEmpty(typeCode, forKey: .typeCode)
		try container.encodeIfPresent(price, forKey: .price)
		try container.encodeIfPresent(label, forKey: .label) // Dolibarr compatibility => v23
		try container.encodeIfPresent(label, forKey: .movementLabel) // Dolibarr compatibility < v23
		try container.encodeIfPresent(inventoryCode, forKey: .inventoryCode) // Dolibarr compatibility < v23
		try container.encodeIfPresent(inventoryCode, forKey: .movementCode) // Dolibarr compatibility => v23
		if let originType, !originType.isEmpty, let originId, !originId.isEmpty, originId != "0" {
			try container.encode(originType, forKey: .originType)
			try container.encode(originId, forKey: .originId)
		}
		try container.encodeIfPresent(Self.day(dateModify), forKey: .dateModify)
		try container.encodeIfPresentAndNotEmpty(batch, forKey: .batch) // Dolibarr compatibility => v23

		var writeContainer = encoder.container(keyedBy: WriteCodingKeys.self)
		try writeContainer.encodeIfPresentAndNotEmpty(batch, forKey: .lot) // Dolibarr compatibility < v23
		let sellByDay = Self.day(sellBy)
		try writeContainer.encodeIfPresent(sellByDay, forKey: .sellBy) // Dolibarr compatibility => v23
		try writeContainer.encodeIfPresent(sellByDay, forKey: .legacySellBy) // Dolibarr compatibility < v23
		let eatByDay = Self.day(eatBy)
		try writeContainer.encodeIfPresent(eatByDay, forKey: .eatBy) // Dolibarr compatibility => v23
		try writeContainer.encodeIfPresent(eatByDay, forKey: .legacyEatBy) // Dolibarr compatibility < v23
	}

	/// Formats a timestamp as `YYYY-MM-DD`, the only date format `POST /stockmovements` accepts.
	///
	/// Uses the current time zone, as Dolibarr returns lot dates at midnight in its own time zone:
	/// in GMT, a date from a server east of Greenwich would be sent back as the day before.
	private static func day(_ timestamp: Int?) -> String? {
		guard let timestamp, timestamp > 0 else { return nil }
		let style = Date.VerbatimFormatStyle(
			format: "\(year: .padded(4))-\(month: .twoDigits)-\(day: .twoDigits)",
			timeZone: .current,
			calendar: Calendar(identifier: .gregorian)
		)
		return Date(timeIntervalSince1970: TimeInterval(timestamp)).formatted(style)
	}

	public static func == (lhs: DolibarrStockMovement, rhs: DolibarrStockMovement) -> Bool {
		lhs.id == rhs.id
		&& lhs.productId == rhs.productId
		&& lhs.warehouseId == rhs.warehouseId
		&& lhs.arrayOptions == rhs.arrayOptions
		&& lhs.originId == rhs.originId
		&& lhs.originType == rhs.originType
		&& lhs.quantity == rhs.quantity
		&& lhs.typeCode == rhs.typeCode
		&& lhs.label == rhs.label
		&& lhs.price == rhs.price
		&& lhs.inventoryCode == rhs.inventoryCode
		&& lhs.dateModify == rhs.dateModify
		&& lhs.userAuthorId == rhs.userAuthorId
		&& lhs.tms == rhs.tms
		&& lhs.batch == rhs.batch
		&& lhs.sellBy == rhs.sellBy
		&& lhs.eatBy == rhs.eatBy
	}

}
