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
//  DolibarrMOLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single line of a Dolibarr manufacturing order, the Dolibarr `MoLine` object.
///
/// Dolibarr creates the lines of a manufacturing order from its BOM: a line to produce for the
/// product, and a line to consume for each BOM line. Producing and consuming adds a produced or
/// consumed line, whose ``productionLineId`` is the line it records and ``stockMovementId`` the stock movement.
/// See ``role``.
///
/// The `/mos` API has no line routes: the lines are read-only. Dolibarr sorts them by `position`, decoded into ``rang``.
///
/// - Note: Requires the **MRP** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrMO``
/// - SeeAlso: ``DolibarrMOProduction``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrMOLine: CommonBusinessObjectLine {

	// MARK: - Properties

	/// Associated manufacturing order ID
	///
	/// - Mapped Dolibarr property: **fk_mo**
	public var moId: String?

	/// ID of the object the line comes from, such as the BOM line
	///
	/// - Mapped Dolibarr property: **origin_id**
	public var originId: String?

	/// Type of the object the line comes from, such as `bomline`
	///
	/// - Mapped Dolibarr property: **origin_type**
	public var originType: String?

	/// Product ID
	///
	/// - Mapped Dolibarr property: **fk_product**
	public var productId: String?

	/// Warehouse ID, of the stock movement for a consumed or produced line
	///
	/// - Mapped Dolibarr property: **fk_warehouse**
	public var warehouseId: String?

	/// Quantity to consume or produce, or consumed or produced
	///
	/// - Mapped Dolibarr property: **qty**
	public var quantity: String

	/// Frozen quantity flag: `1` when the quantity doesn't change with the quantity to produce
	///
	/// - Mapped Dolibarr property: **qty_frozen**
	public var quantityFrozen: String?

	/// Disabled stock change flag: `1` when consuming the product doesn't change the stock
	///
	/// - Mapped Dolibarr property: **disable_stock_change**
	public var disableStockChange: String?

	/// Lot or serial number, for a consumed or produced line
	public var batch: String?

	/// Line role: `toconsume`, `toproduce`, `consumed` or `produced`
	public var role: String?

	/// ID of the line to consume or to produce that a consumed or produced line records
	///
	/// - Mapped Dolibarr property: **fk_mrp_production**
	public var productionLineId: String?

	/// ID of the stock movement of a consumed or produced line
	///
	/// - Mapped Dolibarr property: **fk_stock_movement**
	public var stockMovementId: String?

	/// Unit ID, from the units dictionary, returned by Dolibarr v23+
	///
	/// - Mapped Dolibarr property: **fk_unit**
	public var unitId: String?

	/// Default workstation ID, for a service line
	///
	/// - Mapped Dolibarr property: **fk_default_workstation**
	public var defaultWorkstationId: String?

	/// ID of the user who created the line
	///
	/// - Mapped Dolibarr property: **fk_user_creat**
	public var userCreateId: String?

	/// Line creation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_creation**
	public var dateCreation: Int?

	// Computed

	/// Quantity as a number, `0` when unparsable
	public var quantityValue: Double {
		Double(quantity) ?? 0
	}

	/// Whether the quantity doesn't change with the quantity to produce
	public var isQuantityFrozen: Bool {
		quantityFrozen == "1"
	}

	/// Whether consuming the product doesn't change the stock
	public var disablesStockChange: Bool {
		disableStockChange == "1"
	}

	/// Whether the line is a component to consume
	public var isToConsume: Bool {
		role == "toconsume"
	}

	/// Whether the line is a product to produce
	public var isToProduce: Bool {
		role == "toproduce"
	}

	/// Whether the line records a consumption
	public var isConsumed: Bool {
		role == "consumed"
	}

	/// Whether the line records a production
	public var isProduced: Bool {
		role == "produced"
	}

	/// Line creation date
	public var dateCreated: Date? {
		guard let dateCreation else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dateCreation))
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case moId = "fk_mo"
		case originId = "origin_id"
		case originType = "origin_type"
		case productId = "fk_product"
		case warehouseId = "fk_warehouse"
		case quantity = "qty"
		case quantityFrozen = "qty_frozen"
		case disableStockChange = "disable_stock_change"
		case batch
		case role
		case productionLineId = "fk_mrp_production"
		case stockMovementId = "fk_stock_movement"
		case unitId = "fk_unit"
		case defaultWorkstationId = "fk_default_workstation"
		case userCreateId = "fk_user_creat"
		case dateCreation = "date_creation"
		case position
	}

	// MARK: - Inits

	public init(
		moId: String? = nil,
		originId: String? = nil,
		originType: String? = nil,
		productId: String? = nil,
		warehouseId: String? = nil,
		quantity: String = "1",
		quantityFrozen: String? = nil,
		disableStockChange: String? = nil,
		batch: String? = nil,
		role: String? = nil,
		productionLineId: String? = nil,
		stockMovementId: String? = nil,
		unitId: String? = nil,
		defaultWorkstationId: String? = nil,
		userCreateId: String? = nil,
		dateCreation: Int? = nil,
		id: String = "",
		rang: String = "",
		arrayOptions: [String: MultiType]? = nil
	) {
		self.moId = moId
		self.originId = originId
		self.originType = originType
		self.productId = productId
		self.warehouseId = warehouseId
		self.quantity = quantity
		self.quantityFrozen = quantityFrozen
		self.disableStockChange = disableStockChange
		self.batch = batch
		self.role = role
		self.productionLineId = productionLineId
		self.stockMovementId = stockMovementId
		self.unitId = unitId
		self.defaultWorkstationId = defaultWorkstationId
		self.userCreateId = userCreateId
		self.dateCreation = dateCreation
		super.init(id: id, rang: rang, arrayOptions: arrayOptions)
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.moId = try container.decodeIdIfPresent(forKey: .moId)
			self.originId = try container.decodeIdIfPresent(forKey: .originId)
			self.originType = try Self.nonEmptyString(in: container, forKey: .originType)
			self.productId = try container.decodeIdIfPresent(forKey: .productId)
			self.warehouseId = try container.decodeIdIfPresent(forKey: .warehouseId)
			self.quantity = try container.decodeIfPresent(MultiType.self, forKey: .quantity)?.stringValue ?? "1"
			self.quantityFrozen = try container.decodeIfPresent(MultiType.self, forKey: .quantityFrozen)?.stringValue
			self.disableStockChange = try container.decodeIfPresent(MultiType.self, forKey: .disableStockChange)?.stringValue
			self.batch = try Self.nonEmptyString(in: container, forKey: .batch)
			self.role = try Self.nonEmptyString(in: container, forKey: .role)
			self.productionLineId = try container.decodeIdIfPresent(forKey: .productionLineId)
			self.stockMovementId = try container.decodeIdIfPresent(forKey: .stockMovementId)
			self.unitId = try container.decodeIdIfPresent(forKey: .unitId)
			self.defaultWorkstationId = try container.decodeIdIfPresent(forKey: .defaultWorkstationId)
			self.userCreateId = try container.decodeIdIfPresent(forKey: .userCreateId)
			self.dateCreation = try container.decodeTimestampIfPresent(forKey: .dateCreation)
			let position = try container.decodeIfPresent(MultiType.self, forKey: .position)?.stringValue
			try super.init(from: decoder)
			// MO lines are sorted by position, as they have no rang
			if rang.isEmpty, let position {
				self.rang = position
			}
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decoded", level: .info, category: .api)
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

	public init(copying source: DolibarrMOLine) {
		self.moId = source.moId
		self.originId = source.originId
		self.originType = source.originType
		self.productId = source.productId
		self.warehouseId = source.warehouseId
		self.quantity = source.quantity
		self.quantityFrozen = source.quantityFrozen
		self.disableStockChange = source.disableStockChange
		self.batch = source.batch
		self.role = source.role
		self.productionLineId = source.productionLineId
		self.stockMovementId = source.stockMovementId
		self.unitId = source.unitId
		self.defaultWorkstationId = source.defaultWorkstationId
		self.userCreateId = source.userCreateId
		self.dateCreation = source.dateCreation
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrMOLine) {
		self.moId = source.moId
		self.originId = source.originId
		self.originType = source.originType
		self.productId = source.productId
		self.warehouseId = source.warehouseId
		self.quantity = source.quantity
		self.quantityFrozen = source.quantityFrozen
		self.disableStockChange = source.disableStockChange
		self.batch = source.batch
		self.role = source.role
		self.productionLineId = source.productionLineId
		self.stockMovementId = source.stockMovementId
		self.unitId = source.unitId
		self.defaultWorkstationId = source.defaultWorkstationId
		self.userCreateId = source.userCreateId
		self.dateCreation = source.dateCreation
		super.copy(source)
	}

	/// A non-empty string, decoded from a string or a number
	private static func nonEmptyString(in container: KeyedDecodingContainer<CodingKeys>, forKey key: CodingKeys) throws -> String? {
		guard let value = try container.decodeIfPresent(MultiType.self, forKey: key)?.stringValue, !value.isEmpty else {
			return nil
		}
		return value
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(optional: moId)
		hasher.combine(optional: originId)
		hasher.combine(optional: originType)
		hasher.combine(optional: productId)
		hasher.combine(optional: warehouseId)
		hasher.combine(quantity)
		hasher.combine(optional: quantityFrozen)
		hasher.combine(optional: disableStockChange)
		hasher.combine(optional: batch)
		hasher.combine(optional: role)
		hasher.combine(optional: productionLineId)
		hasher.combine(optional: stockMovementId)
		hasher.combine(optional: unitId)
		hasher.combine(optional: defaultWorkstationId)
		hasher.combine(optional: userCreateId)
		hasher.combine(optional: dateCreation)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrMOLine else { return false }
		return moId == other.moId
		&& originId == other.originId
		&& originType == other.originType
		&& productId == other.productId
		&& warehouseId == other.warehouseId
		&& quantity == other.quantity
		&& quantityFrozen == other.quantityFrozen
		&& disableStockChange == other.disableStockChange
		&& batch == other.batch
		&& role == other.role
		&& productionLineId == other.productionLineId
		&& stockMovementId == other.stockMovementId
		&& unitId == other.unitId
		&& defaultWorkstationId == other.defaultWorkstationId
		&& userCreateId == other.userCreateId
		&& dateCreation == other.dateCreation
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		// The /mos API has no line routes: the line is encoded for storage and round trips only
		try container.encodeIfPresentAndNotEmpty(moId, forKey: .moId)
		try container.encodeIfPresentAndNotEmpty(originId, forKey: .originId)
		try container.encodeIfPresentAndNotEmpty(originType, forKey: .originType)
		try container.encodeIfPresentAndNotEmpty(productId, forKey: .productId)
		try container.encodeIfPresentAndNotEmpty(warehouseId, forKey: .warehouseId)
		try container.encodeIfNotEmpty(quantity, forKey: .quantity)
		try container.encodeIfPresentAndNotEmpty(quantityFrozen, forKey: .quantityFrozen)
		try container.encodeIfPresentAndNotEmpty(disableStockChange, forKey: .disableStockChange)
		try container.encodeIfPresentAndNotEmpty(batch, forKey: .batch)
		try container.encodeIfPresentAndNotEmpty(role, forKey: .role)
		try container.encodeIfPresentAndNotEmpty(productionLineId, forKey: .productionLineId)
		try container.encodeIfPresentAndNotEmpty(stockMovementId, forKey: .stockMovementId)
		try container.encodeIfPresentAndNotEmpty(unitId, forKey: .unitId)
		try container.encodeIfPresentAndNotEmpty(defaultWorkstationId, forKey: .defaultWorkstationId)
		try container.encodeIfPresentAndNotEmpty(userCreateId, forKey: .userCreateId)
		try container.encodeIfPresentAndNotZero(dateCreation, forKey: .dateCreation)
		try container.encodeIfNotEmpty(rang, forKey: .position)
		try super.encode(to: encoder)
	}

}
