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
//  DolibarrBOMLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single line of a Dolibarr bill of materials, the Dolibarr `BOMLine` object.
///
/// A line is a component, ``productId``, consumed in ``quantity`` to make the BOM quantity of the
/// BOM product, or a service, such as a workstation operation. A component that has its own BOM
/// can point to it with ``childBomId``.
///
/// Dolibarr sorts the lines by `position`, decoded into ``rang``.
///
/// ## Writing BOM lines
///
/// The encoded body is used to add and modify a line:
/// - `POST /boms/{id}/lines` requires ``productId`` (`fk_product`) and ``quantity`` (`qty`), and returns the new line ID.
/// - `PUT /boms/{id}/lines/{lineid}` doesn't change the product or the child BOM: Dolibarr ignores `fk_product` and `fk_bom_child`.
/// - `DELETE /boms/{id}/lines/{lineid}` has no body.
///
/// ``bomId`` and ``description`` are read-only: Dolibarr takes the BOM from the route and doesn't save a line description.
///
/// - Note: Requires the **BOM** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrBOM``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrBOMLine: CommonBusinessObjectLine {

	// MARK: - Properties

	/// Associated BOM ID (read-only)
	///
	/// - Mapped Dolibarr property: **fk_bom**
	public var bomId: String?

	/// Component product or service ID
	///
	/// - Mapped Dolibarr property: **fk_product**
	public var productId: String?

	/// ID of the component's own BOM, only sent when adding the line
	///
	/// - Mapped Dolibarr property: **fk_bom_child**
	public var childBomId: String?

	/// Line description (read-only)
	public var description: String?

	/// Quantity of the component consumed for the BOM quantity
	///
	/// - Mapped Dolibarr property: **qty**
	public var quantity: String

	/// Frozen quantity flag: `1` when the quantity doesn't change with the quantity to produce
	///
	/// - Mapped Dolibarr property: **qty_frozen**
	public var quantityFrozen: String?

	/// Disabled stock change flag: `1` when consuming the component doesn't change the stock
	///
	/// - Mapped Dolibarr property: **disable_stock_change**
	public var disableStockChange: String?

	/// Manufacturing efficiency, from `0` (excluded) to `1`, `1` by default: the quantity consumed is divided by it
	public var efficiency: String

	/// Unit ID, from the units dictionary
	///
	/// - Mapped Dolibarr property: **fk_unit**
	public var unitId: String?

	/// Default workstation ID, for a service line
	///
	/// - Mapped Dolibarr property: **fk_default_workstation**
	public var defaultWorkstationId: String?

	// Computed

	/// Quantity as a number, `0` when unparsable
	public var quantityValue: Double {
		Double(quantity) ?? 0
	}

	/// Efficiency as a number, `1` when unparsable
	public var efficiencyValue: Double {
		Double(efficiency) ?? 1
	}

	/// Whether the quantity doesn't change with the quantity to produce
	public var isQuantityFrozen: Bool {
		quantityFrozen == "1"
	}

	/// Whether consuming the component doesn't change the stock
	public var disablesStockChange: Bool {
		disableStockChange == "1"
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case bomId = "fk_bom"
		case productId = "fk_product"
		case childBomId = "fk_bom_child"
		case description
		case quantity = "qty"
		case quantityFrozen = "qty_frozen"
		case disableStockChange = "disable_stock_change"
		case efficiency
		case unitId = "fk_unit"
		case defaultWorkstationId = "fk_default_workstation"
		case position
	}

	// MARK: - Inits

	public init(
		bomId: String? = nil,
		productId: String? = nil,
		childBomId: String? = nil,
		description: String? = nil,
		quantity: String = "1",
		quantityFrozen: String? = nil,
		disableStockChange: String? = nil,
		efficiency: String = "1",
		unitId: String? = nil,
		defaultWorkstationId: String? = nil,
		id: String = "",
		rang: String = "",
		arrayOptions: [String: MultiType]? = nil
	) {
		self.bomId = bomId
		self.productId = productId
		self.childBomId = childBomId
		self.description = description
		self.quantity = quantity
		self.quantityFrozen = quantityFrozen
		self.disableStockChange = disableStockChange
		self.efficiency = efficiency
		self.unitId = unitId
		self.defaultWorkstationId = defaultWorkstationId
		super.init(id: id, rang: rang, arrayOptions: arrayOptions)
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.bomId = try container.decodeIdIfPresent(forKey: .bomId)
			self.productId = try container.decodeIdIfPresent(forKey: .productId)
			self.childBomId = try container.decodeIdIfPresent(forKey: .childBomId)
			let description = try container.decodeIfPresent(String.self, forKey: .description)
			self.description = description?.isEmpty == false ? description : nil
			self.quantity = try container.decodeIfPresent(MultiType.self, forKey: .quantity)?.stringValue ?? "1"
			self.quantityFrozen = try container.decodeIfPresent(MultiType.self, forKey: .quantityFrozen)?.stringValue
			self.disableStockChange = try container.decodeIfPresent(MultiType.self, forKey: .disableStockChange)?.stringValue
			let efficiency = try container.decodeIfPresent(MultiType.self, forKey: .efficiency)?.stringValue ?? ""
			self.efficiency = efficiency.isEmpty ? "1" : efficiency
			self.unitId = try container.decodeIdIfPresent(forKey: .unitId)
			self.defaultWorkstationId = try container.decodeIdIfPresent(forKey: .defaultWorkstationId)
			let position = try container.decodeIfPresent(MultiType.self, forKey: .position)?.stringValue
			try super.init(from: decoder)
			// BOM lines are sorted by position, as they have no rang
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

	public init(copying source: DolibarrBOMLine) {
		self.bomId = source.bomId
		self.productId = source.productId
		self.childBomId = source.childBomId
		self.description = source.description
		self.quantity = source.quantity
		self.quantityFrozen = source.quantityFrozen
		self.disableStockChange = source.disableStockChange
		self.efficiency = source.efficiency
		self.unitId = source.unitId
		self.defaultWorkstationId = source.defaultWorkstationId
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrBOMLine) {
		self.bomId = source.bomId
		self.productId = source.productId
		self.childBomId = source.childBomId
		self.description = source.description
		self.quantity = source.quantity
		self.quantityFrozen = source.quantityFrozen
		self.disableStockChange = source.disableStockChange
		self.efficiency = source.efficiency
		self.unitId = source.unitId
		self.defaultWorkstationId = source.defaultWorkstationId
		super.copy(source)
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(optional: bomId)
		hasher.combine(optional: productId)
		hasher.combine(optional: childBomId)
		hasher.combine(optional: description)
		hasher.combine(quantity)
		hasher.combine(optional: quantityFrozen)
		hasher.combine(optional: disableStockChange)
		hasher.combine(efficiency)
		hasher.combine(optional: unitId)
		hasher.combine(optional: defaultWorkstationId)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrBOMLine else { return false }
		return bomId == other.bomId
		&& productId == other.productId
		&& childBomId == other.childBomId
		&& description == other.description
		&& quantity == other.quantity
		&& quantityFrozen == other.quantityFrozen
		&& disableStockChange == other.disableStockChange
		&& efficiency == other.efficiency
		&& unitId == other.unitId
		&& defaultWorkstationId == other.defaultWorkstationId
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfPresentAndNotEmpty(productId, forKey: .productId)
		try container.encodeIfPresentAndNotEmpty(childBomId, forKey: .childBomId)
		try container.encodeIfNotEmpty(quantity, forKey: .quantity)
		try container.encodeIfPresentAndNotEmpty(quantityFrozen, forKey: .quantityFrozen)
		try container.encodeIfPresentAndNotEmpty(disableStockChange, forKey: .disableStockChange)
		try container.encodeIfNotEmpty(efficiency, forKey: .efficiency)
		try container.encodeIfPresentAndNotEmpty(unitId, forKey: .unitId)
		try container.encodeIfPresentAndNotEmpty(defaultWorkstationId, forKey: .defaultWorkstationId)
		// The line routes read position, not rang
		try container.encodeIfNotEmpty(rang, forKey: .position)
		try super.encode(to: encoder)
	}

}
