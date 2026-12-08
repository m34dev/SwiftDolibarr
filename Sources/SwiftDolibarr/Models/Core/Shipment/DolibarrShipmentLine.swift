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
//  DolibarrShipmentLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single line of a Dolibarr shipment, the Dolibarr `ExpeditionLigne` object.
///
/// A line ships a quantity of an order line, ``originLineId``, from a warehouse, ``warehouseId``.
/// Dolibarr groups the shipment lines of the same order line into one line: when they ship from
/// several warehouses, ``warehouseId`` is unset and ``warehouseDetails`` lists each warehouse.
///
/// Unlike order lines, shipment lines don't inherit ``CommonCommercialTransactionObjectLine``:
/// the `/shipments` API removes the tax rate, the discount and the line totals.
///
/// ## Encoding
///
/// The encoded body is a line of `POST /shipments`. Dolibarr v18 reads `origin_line_id`, and v20+
/// `fk_elementdet`, `fk_element` and `element_type`, so both names are sent. The product, the
/// description and the unit are only read by Dolibarr develop, for the lines of a shipment without
/// an order. Product data, the ordered quantity, weights and the unit price are read-only.
///
/// - Note: Requires the **Expedition** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrShipment``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrShipmentLine: CommonBusinessObjectLine {

	// MARK: - Properties

	/// Associated shipment ID (read-only)
	///
	/// - Mapped Dolibarr property: **fk_expedition**
	public var shipmentId: String?

	/// Shipped order line ID
	///
	/// - Mapped Dolibarr property: **fk_elementdet** (v20+), or **fk_origin_line**, **origin_line_id** (legacy)
	public var originLineId: String?

	/// Shipped order ID
	///
	/// - Mapped Dolibarr property: **fk_element** (v20+), or **origin_id** (legacy)
	public var originId: String?

	/// Type of the shipped object, `commande` for an order
	///
	/// - Mapped Dolibarr property: **element_type** (v20+), or **origin_type** (legacy)
	public var originType: String?

	/// Warehouse the line ships from, unset when it ships from several warehouses
	///
	/// - Mapped Dolibarr property: **entrepot_id**
	public var warehouseId: String?

	/// Shipped quantity
	///
	/// - Mapped Dolibarr property: **qty_shipped**, or **qty** (sent)
	public var quantityShipped: String?

	/// Ordered quantity of the order line (read-only)
	///
	/// - Mapped Dolibarr property: **qty_asked**
	public var quantityOrdered: String?

	/// Product ID, only sent for a shipment without an order (Dolibarr develop)
	///
	/// - Mapped Dolibarr property: **fk_product**
	public var productId: String?

	/// Product reference (read-only)
	///
	/// - Mapped Dolibarr property: **product_ref**
	public var productRef: String?

	/// Product label (read-only)
	///
	/// - Mapped Dolibarr property: **product_label**
	public var productLabel: String?

	/// Product type code (read-only): `0` for a product, `1` for a service
	///
	/// - Mapped Dolibarr property: **product_type**
	public var productTypeCode: String?

	/// Product managed in lots or serial numbers (read-only): `0` no, `1` lots, `2` serial numbers
	///
	/// - Mapped Dolibarr property: **product_tobatch**
	public var productToBatch: String?

	/// Line custom label of the order line (read-only)
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String?

	/// Line description, only sent for a shipment without an order (Dolibarr develop)
	///
	/// - Mapped Dolibarr property: **description**, or **desc**
	public var description: String?

	/// Unit ID, only sent for a shipment without an order (Dolibarr develop)
	///
	/// - Mapped Dolibarr property: **fk_unit**
	public var unitId: String?

	/// Unit price excluding tax of the order line (read-only)
	///
	/// - Mapped Dolibarr property: **subprice**
	public var unitPriceExclTax: String?

	/// Product unit weight (read-only)
	///
	/// - Mapped Dolibarr property: **weight**
	public var weight: String?

	/// Product weight unit (read-only), a power of ten of kilograms, e.g. `0` for kg, `-3` for g
	///
	/// - Mapped Dolibarr property: **weight_units**
	public var weightUnits: String?

	/// Product unit volume (read-only)
	///
	/// - Mapped Dolibarr property: **volume**
	public var volume: String?

	/// Product volume unit (read-only), a power of ten of cubic metres, e.g. `0` for m³, `-3` for dm³
	///
	/// - Mapped Dolibarr property: **volume_units**
	public var volumeUnits: String?

	/// Quantity shipped from each warehouse (read-only)
	///
	/// - Mapped Dolibarr property: **details_entrepot**
	public var warehouseDetails: [DolibarrShipmentLineWarehouse]?

	/// Lots or serial numbers shipped, with the **Lots / Serial numbers** module
	///
	/// Sent with the lines of `POST /shipments`, which reads them on Dolibarr develop.
	///
	/// - Mapped Dolibarr property: **detail_batch**
	public var batches: [DolibarrShipmentLineBatch]?

	// Computed

	/// Shipped quantity as a number, `0` when missing or unparsable
	public var quantityShippedValue: Double {
		Double(quantityShipped ?? "") ?? 0
	}

	/// Ordered quantity as a number, `0` when missing or unparsable
	public var quantityOrderedValue: Double {
		Double(quantityOrdered ?? "") ?? 0
	}

	/// Associated product type
	public var productType: ProductType? {
		guard let productTypeCode else { return nil }
		return ProductType.allProductTypes.first(where: { $0.code == productTypeCode }) ?? .unknown
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case shipmentId = "fk_expedition"
		case originLineId = "fk_elementdet"
		case originLineIdLegacy = "fk_origin_line"
		case originLineIdSent = "origin_line_id"
		case originId = "fk_element"
		case originIdLegacy = "origin_id"
		case originType = "element_type"
		case originTypeLegacy = "origin_type"
		case warehouseId = "entrepot_id"
		case quantityShipped = "qty_shipped"
		case quantity = "qty"
		case quantityOrdered = "qty_asked"
		case productId = "fk_product"
		case productRef = "product_ref"
		case productLabel = "product_label"
		case productTypeCode = "product_type"
		case productToBatch = "product_tobatch"
		case label
		case description
		case descriptionLegacy = "desc"
		case unitId = "fk_unit"
		case unitPriceExclTax = "subprice"
		case weight
		case weightUnits = "weight_units"
		case volume
		case volumeUnits = "volume_units"
		case warehouseDetails = "details_entrepot"
		case batches = "detail_batch"
	}

	// MARK: - Inits

	public init(
		shipmentId: String? = nil,
		originLineId: String? = nil,
		originId: String? = nil,
		originType: String? = nil,
		warehouseId: String? = nil,
		quantityShipped: String? = nil,
		quantityOrdered: String? = nil,
		productId: String? = nil,
		productRef: String? = nil,
		productLabel: String? = nil,
		productTypeCode: String? = nil,
		productToBatch: String? = nil,
		label: String? = nil,
		description: String? = nil,
		unitId: String? = nil,
		unitPriceExclTax: String? = nil,
		weight: String? = nil,
		weightUnits: String? = nil,
		volume: String? = nil,
		volumeUnits: String? = nil,
		warehouseDetails: [DolibarrShipmentLineWarehouse]? = nil,
		batches: [DolibarrShipmentLineBatch]? = nil,
		id: String = "",
		rang: String = "",
		arrayOptions: [String: MultiType]? = nil
	) {
		self.shipmentId = shipmentId
		self.originLineId = originLineId
		self.originId = originId
		self.originType = originType
		self.warehouseId = warehouseId
		self.quantityShipped = quantityShipped
		self.quantityOrdered = quantityOrdered
		self.productId = productId
		self.productRef = productRef
		self.productLabel = productLabel
		self.productTypeCode = productTypeCode
		self.productToBatch = productToBatch
		self.label = label
		self.description = description
		self.unitId = unitId
		self.unitPriceExclTax = unitPriceExclTax
		self.weight = weight
		self.weightUnits = weightUnits
		self.volume = volume
		self.volumeUnits = volumeUnits
		self.warehouseDetails = warehouseDetails
		self.batches = batches
		super.init(id: id, rang: rang, arrayOptions: arrayOptions)
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.shipmentId = try container.decodeIdIfPresent(forKey: .shipmentId)
			self.originLineId = try container.decodeIdIfPresent(forKey: .originLineId)
				?? container.decodeIdIfPresent(forKey: .originLineIdLegacy)
				?? container.decodeIdIfPresent(forKey: .originLineIdSent)
			self.originId = try container.decodeIdIfPresent(forKey: .originId)
				?? container.decodeIdIfPresent(forKey: .originIdLegacy)
			self.originType = try Self.nonEmptyString(in: container, forKey: .originType)
				?? Self.nonEmptyString(in: container, forKey: .originTypeLegacy)
			self.warehouseId = try container.decodeIdIfPresent(forKey: .warehouseId)
			self.quantityShipped = try container.decodeIfPresent(MultiType.self, forKey: .quantityShipped)?.stringValue
				?? container.decodeIfPresent(MultiType.self, forKey: .quantity)?.stringValue
			self.quantityOrdered = try container.decodeIfPresent(MultiType.self, forKey: .quantityOrdered)?.stringValue
			self.productId = try container.decodeIdIfPresent(forKey: .productId)
			self.productRef = try container.decodeIfPresent(MultiType.self, forKey: .productRef)?.stringValue
			self.productLabel = try container.decodeIfPresent(String.self, forKey: .productLabel)
			self.productTypeCode = try container.decodeIfPresent(MultiType.self, forKey: .productTypeCode)?.stringValue
			self.productToBatch = try container.decodeIfPresent(MultiType.self, forKey: .productToBatch)?.stringValue
			self.label = try container.decodeIfPresent(String.self, forKey: .label)
			self.description = try container.decodeIfPresent(String.self, forKey: .description)
				?? container.decodeIfPresent(String.self, forKey: .descriptionLegacy)
			self.unitId = try container.decodeIdIfPresent(forKey: .unitId)
			self.unitPriceExclTax = try container.decodeIfPresent(MultiType.self, forKey: .unitPriceExclTax)?.stringValue
			self.weight = try container.decodeIfPresent(MultiType.self, forKey: .weight)?.stringValue
			self.weightUnits = try container.decodeIfPresent(MultiType.self, forKey: .weightUnits)?.stringValue
			self.volume = try container.decodeIfPresent(MultiType.self, forKey: .volume)?.stringValue
			self.volumeUnits = try container.decodeIfPresent(MultiType.self, forKey: .volumeUnits)?.stringValue
			// Dolibarr returns null, or no key, when there is nothing to detail
			self.warehouseDetails = try? container.decodeIfPresent([DolibarrShipmentLineWarehouse].self, forKey: .warehouseDetails)
			self.batches = try? container.decodeIfPresent([DolibarrShipmentLineBatch].self, forKey: .batches)
			try super.init(from: decoder)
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

	public init(copying source: DolibarrShipmentLine) {
		self.shipmentId = source.shipmentId
		self.originLineId = source.originLineId
		self.originId = source.originId
		self.originType = source.originType
		self.warehouseId = source.warehouseId
		self.quantityShipped = source.quantityShipped
		self.quantityOrdered = source.quantityOrdered
		self.productId = source.productId
		self.productRef = source.productRef
		self.productLabel = source.productLabel
		self.productTypeCode = source.productTypeCode
		self.productToBatch = source.productToBatch
		self.label = source.label
		self.description = source.description
		self.unitId = source.unitId
		self.unitPriceExclTax = source.unitPriceExclTax
		self.weight = source.weight
		self.weightUnits = source.weightUnits
		self.volume = source.volume
		self.volumeUnits = source.volumeUnits
		self.warehouseDetails = source.warehouseDetails
		self.batches = source.batches
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrShipmentLine) {
		self.shipmentId = source.shipmentId
		self.originLineId = source.originLineId
		self.originId = source.originId
		self.originType = source.originType
		self.warehouseId = source.warehouseId
		self.quantityShipped = source.quantityShipped
		self.quantityOrdered = source.quantityOrdered
		self.productId = source.productId
		self.productRef = source.productRef
		self.productLabel = source.productLabel
		self.productTypeCode = source.productTypeCode
		self.productToBatch = source.productToBatch
		self.label = source.label
		self.description = source.description
		self.unitId = source.unitId
		self.unitPriceExclTax = source.unitPriceExclTax
		self.weight = source.weight
		self.weightUnits = source.weightUnits
		self.volume = source.volume
		self.volumeUnits = source.volumeUnits
		self.warehouseDetails = source.warehouseDetails
		self.batches = source.batches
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
		hasher.combine(optional: shipmentId)
		hasher.combine(optional: originLineId)
		hasher.combine(optional: originId)
		hasher.combine(optional: originType)
		hasher.combine(optional: warehouseId)
		hasher.combine(optional: quantityShipped)
		hasher.combine(optional: quantityOrdered)
		hasher.combine(optional: productId)
		hasher.combine(optional: productRef)
		hasher.combine(optional: productLabel)
		hasher.combine(optional: productTypeCode)
		hasher.combine(optional: productToBatch)
		hasher.combine(optional: label)
		hasher.combine(optional: description)
		hasher.combine(optional: unitId)
		hasher.combine(optional: unitPriceExclTax)
		hasher.combine(optional: weight)
		hasher.combine(optional: weightUnits)
		hasher.combine(optional: volume)
		hasher.combine(optional: volumeUnits)
		hasher.combine(optional: warehouseDetails)
		hasher.combine(optional: batches)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrShipmentLine else { return false }
		return shipmentId == other.shipmentId
		&& originLineId == other.originLineId
		&& originId == other.originId
		&& originType == other.originType
		&& warehouseId == other.warehouseId
		&& quantityShipped == other.quantityShipped
		&& quantityOrdered == other.quantityOrdered
		&& productId == other.productId
		&& productRef == other.productRef
		&& productLabel == other.productLabel
		&& productTypeCode == other.productTypeCode
		&& productToBatch == other.productToBatch
		&& label == other.label
		&& description == other.description
		&& unitId == other.unitId
		&& unitPriceExclTax == other.unitPriceExclTax
		&& weight == other.weight
		&& weightUnits == other.weightUnits
		&& volume == other.volume
		&& volumeUnits == other.volumeUnits
		&& warehouseDetails == other.warehouseDetails
		&& batches == other.batches
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		// v18 reads origin_line_id, v20+ fk_elementdet, falling back to origin_line_id
		try container.encodeIfPresentAndNotEmpty(originLineId, forKey: .originLineId)
		try container.encodeIfPresentAndNotEmpty(originLineId, forKey: .originLineIdSent)
		try container.encodeIfPresentAndNotEmpty(originId, forKey: .originId)
		try container.encodeIfPresentAndNotEmpty(originId, forKey: .originIdLegacy)
		try container.encodeIfPresentAndNotEmpty(originType, forKey: .originType)
		try container.encodeIfPresentAndNotEmpty(originType, forKey: .originTypeLegacy)
		try container.encodeIfPresentAndNotEmpty(warehouseId, forKey: .warehouseId)
		try container.encodeIfPresentAndNotEmpty(quantityShipped, forKey: .quantity)
		try container.encodeIfPresentAndNotEmpty(productId, forKey: .productId)
		try container.encodeIfPresentAndNotEmpty(description, forKey: .description)
		try container.encodeIfPresentAndNotEmpty(unitId, forKey: .unitId)
		if let batches, !batches.isEmpty {
			try container.encode(batches, forKey: .batches)
		}
		try super.encode(to: encoder)
	}

}
