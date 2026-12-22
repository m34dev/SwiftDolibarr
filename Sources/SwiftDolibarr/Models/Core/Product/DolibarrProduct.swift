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
//  DolibarrProduct.swift
//  SwiftDolibarr
//
//  Created by William Mead on 16/05/2025.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr product or service object.
///
/// Maps to the Dolibarr `/products` REST API endpoint. The ``type`` property
/// distinguishes between a product and a service via ``ProductType``.
///
/// ## Overview
///
/// Each product has a ``ref``, ``label``, sell/buy statuses, pricing information,
/// and optional stock warehouse data.
///
/// - Note: Requires the **Product** and/or **Service** module to be activated in Dolibarr.
/// - SeeAlso: ``ProductType``
/// - SeeAlso: ``DolibarrProductStockWarehouse``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrProduct: CommonBusinessObject {

	// MARK: - Properties

	// Required

	/// Product reference
	///
	/// - Mapped Dolibarr property: **ref**
	public var ref: String

	/// For sale status code (`tosell` column)
	///
	/// Products don't use the inherited ``statusCode``: their status is ``sellStatus`` and ``buyStatus``.
	///
	/// - Mapped Dolibarr property: **status**
	public var sellStatus: String

	/// For purchase status code (`tobuy` column)
	///
	/// - Mapped Dolibarr property: **status_buy**
	public var buyStatus: String

	/// Product type code, a ``ProductType/code``
	///
	/// - Mapped Dolibarr property: **type**
	public var typeCode: String

	/// Product label
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String

	// Optional

	/// Product description
	///
	/// - Mapped Dolibarr property: **description**
	public var description: String?

	/// Service duration with its unit, such as `1h`
	///
	/// - Mapped Dolibarr property: **duration**
	public var duration: String?

	/// Product nature code, such as raw material or manufactured product
	///
	/// - Mapped Dolibarr property: **finished**
	public var finished: String?

	/// Selling price excluding tax
	///
	/// - Mapped Dolibarr property: **price**
	public var priceExclTax: String?

	/// Selling price including tax
	///
	/// - Mapped Dolibarr property: **price_ttc**
	public var priceInclTax: String?

	/// Minimum selling price excluding tax
	///
	/// - Mapped Dolibarr property: **price_min**
	public var priceMinExclTax: String?

	/// Minimum selling price including tax
	///
	/// - Mapped Dolibarr property: **price_min_ttc**
	public var priceMinInclTax: String?

	/// Base of the selling price: `HT` excluding tax, `TTC` including tax
	///
	/// - Mapped Dolibarr property: **price_base_type**
	public var priceBaseType: String?

	/// Selling price label
	///
	/// - Mapped Dolibarr property: **price_label**
	public var priceLabel: String?

	/// Tax rate in percent
	///
	/// - Mapped Dolibarr property: **tva_tx**
	public var taxRate: String?

	/// Public URL of the product
	///
	/// - Mapped Dolibarr property: **url**
	public var url: String?

	/// Product barcode
	///
	/// - Mapped Dolibarr property: **barcode**
	public var barcode: String?

	/// Product barcode type ID
	///
	/// - Mapped Dolibarr property: **barcode_type**
	public var barcodeType: String?

	/// Stock of the product by warehouse
	///
	/// - Mapped Dolibarr property: **stock_warehouse**
	public var stockWarehouse: DolibarrProductStockWarehouse?

	/// Default warehouse ID
	///
	/// - Mapped Dolibarr property: **fk_default_warehouse**
	public var defaultWarehouseId: String?

	// Computed

	/// Associated product type
	public var type: ProductType {
		guard let type = ProductType.allProductTypes.first(where: { $0.code == typeCode }) else { return .unknown }
		return type
	}

	/// Selling price excluding tax as a number, `0` when the value can't be parsed
	public var priceExclTaxValue: Double {
		priceExclTax.flatMap(Double.init) ?? 0
	}

	/// Selling price including tax as a number, `0` when the value can't be parsed
	public var priceInclTaxValue: Double {
		priceInclTax.flatMap(Double.init) ?? 0
	}

	/// Minimum selling price excluding tax as a number, `0` when the value can't be parsed
	public var priceMinExclTaxValue: Double {
		priceMinExclTax.flatMap(Double.init) ?? 0
	}

	/// Minimum selling price including tax as a number, `0` when the value can't be parsed
	public var priceMinInclTaxValue: Double {
		priceMinInclTax.flatMap(Double.init) ?? 0
	}

	/// Tax rate as a fraction (e.g. `0.2` for 20 %)
	public var taxRateFraction: Double {
		(taxRate.flatMap(Double.init) ?? 0) / 100
	}

	/// Associated product status type, from ``sellStatus`` and ``buyStatus``
	override public var status: DolibarrObjectStatus {
		let combinedStatusCodes = "\(sellStatus)\(buyStatus)"
		guard let status = DolibarrObjectStatus.productsServices.first(where: { $0.code == combinedStatusCodes }) else {
			return .unknown
		}
		return status
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case ref = "ref"
		case sellStatus = "status"
		case buyStatus = "status_buy"
		case typeCode = "type"
		case label
		case description
		case duration
		case finished
		case priceExclTax = "price"
		case priceInclTax = "price_ttc"
		case priceMinExclTax = "price_min"
		case priceMinInclTax = "price_min_ttc"
		case priceBaseType = "price_base_type"
		case priceLabel = "price_label"
		case taxRate = "tva_tx"
		case url
		case barcode
		case barcodeType = "barcode_type"
		case stockWarehouse = "stock_warehouse"
		case defaultWarehouseId = "fk_default_warehouse"
	}

	// MARK: - Inits

	public init(
		ref: String = "",
		sellStatus: String = "1",
		buyStatus: String = "1",
		typeCode: String = "0",
		label: String = "",
		description: String? = nil,
		duration: String? = nil,
		finished: String? = nil,
		priceExclTax: String? = nil,
		priceInclTax: String? = nil,
		priceMinExclTax: String? = nil,
		priceMinInclTax: String? = nil,
		priceBaseType: String? = nil,
		priceLabel: String? = nil,
		taxRate: String? = nil,
		url: String? = nil,
		barcode: String? = nil,
		barcodeType: String? = nil,
		stockWarehouse: DolibarrProductStockWarehouse? = nil,
		defaultWarehouseId: String? = nil,
		id: String = "",
		entityId: String? = nil,
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil,
		creationTimestamp: Int? = nil,
		modificationTimestamp: Int? = nil,
		validationTimestamp: Int? = nil,
		creationUserId: String? = nil,
		modificationUserId: String? = nil,
		validationUserId: String? = nil
	) {
		self.ref = ref
		self.sellStatus = sellStatus
		self.buyStatus = buyStatus
		self.typeCode = typeCode
		self.label = label
		self.description = description
		self.duration = duration
		self.finished = finished
		self.priceExclTax = priceExclTax
		self.priceInclTax = priceInclTax
		self.priceMinExclTax = priceMinExclTax
		self.priceMinInclTax = priceMinInclTax
		self.priceBaseType = priceBaseType
		self.priceLabel = priceLabel
		self.taxRate = taxRate
		self.url = url
		self.barcode = barcode
		self.barcodeType = barcodeType
		self.stockWarehouse = stockWarehouse
		self.defaultWarehouseId = defaultWarehouseId
		super.init(
			id: id,
			entityId: entityId,
			arrayOptions: arrayOptions,
			notePublic: notePublic,
			notePrivate: notePrivate,
			creationTimestamp: creationTimestamp,
			modificationTimestamp: modificationTimestamp,
			validationTimestamp: validationTimestamp,
			creationUserId: creationUserId,
			modificationUserId: modificationUserId,
			validationUserId: validationUserId
		)
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.ref = try container.decode(MultiType.self, forKey: .ref).stringValue
			self.sellStatus = try container.decode(MultiType.self, forKey: .sellStatus).stringValue
			self.buyStatus = try container.decode(MultiType.self, forKey: .buyStatus).stringValue
			self.typeCode = try container.decode(MultiType.self, forKey: .typeCode).stringValue
			self.label = try container.decode(MultiType.self, forKey: .label).stringValue
			self.description = try container.decodeIfPresent(MultiType.self, forKey: .description)?.stringValue
			self.duration = try container.decodeIfPresent(MultiType.self, forKey: .duration)?.stringValue
			self.finished = try container.decodeIfPresent(MultiType.self, forKey: .finished)?.stringValue
			self.priceExclTax = try container.decodeIfPresent(MultiType.self, forKey: .priceExclTax)?.stringValue
			self.priceInclTax = try container.decodeIfPresent(MultiType.self, forKey: .priceInclTax)?.stringValue
			self.priceMinExclTax = try container.decodeIfPresent(MultiType.self, forKey: .priceMinExclTax)?.stringValue
			self.priceMinInclTax = try container.decodeIfPresent(MultiType.self, forKey: .priceMinInclTax)?.stringValue
			self.priceBaseType = try container.decodeIfPresent(MultiType.self, forKey: .priceBaseType)?.stringValue
			self.priceLabel = try container.decodeIfPresent(MultiType.self, forKey: .priceLabel)?.stringValue
			self.taxRate = try container.decodeIfPresent(MultiType.self, forKey: .taxRate)?.stringValue
			self.url = try container.decodeIfPresent(MultiType.self, forKey: .url)?.stringValue
			self.barcode = try container.decodeIfPresent(MultiType.self, forKey: .barcode)?.stringValue
			self.barcodeType = try container.decodeIfPresent(MultiType.self, forKey: .barcodeType)?.stringValue
			if let productStock = try? container.decode(DolibarrProductStockWarehouse.self, forKey: .stockWarehouse) {
				self.stockWarehouse = productStock
			} else {
				self.stockWarehouse = nil
			}
			self.defaultWarehouseId = try container.decodeIdIfPresent(forKey: .defaultWarehouseId)
			try super.init(from: decoder)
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

	public init(copying source: DolibarrProduct) {
		self.ref = source.ref
		self.sellStatus = source.sellStatus
		self.buyStatus = source.buyStatus
		self.typeCode = source.typeCode
		self.label = source.label
		self.description = source.description
		self.duration = source.duration
		self.finished = source.finished
		self.priceExclTax = source.priceExclTax
		self.priceInclTax = source.priceInclTax
		self.priceMinExclTax = source.priceMinExclTax
		self.priceMinInclTax = source.priceMinInclTax
		self.priceBaseType = source.priceBaseType
		self.priceLabel = source.priceLabel
		self.taxRate = source.taxRate
		self.url = source.url
		self.barcode = source.barcode
		self.barcodeType = source.barcodeType
		self.stockWarehouse = source.stockWarehouse
		self.defaultWarehouseId = source.defaultWarehouseId
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrProduct) {
		self.ref = source.ref
		self.sellStatus = source.sellStatus
		self.buyStatus = source.buyStatus
		self.typeCode = source.typeCode
		self.label = source.label
		self.description = source.description
		self.duration = source.duration
		self.finished = source.finished
		self.priceExclTax = source.priceExclTax
		self.priceInclTax = source.priceInclTax
		self.priceMinExclTax = source.priceMinExclTax
		self.priceMinInclTax = source.priceMinInclTax
		self.priceBaseType = source.priceBaseType
		self.priceLabel = source.priceLabel
		self.taxRate = source.taxRate
		self.url = source.url
		self.barcode = source.barcode
		self.barcodeType = source.barcodeType
		self.stockWarehouse = source.stockWarehouse
		self.defaultWarehouseId = source.defaultWarehouseId
		super.copy(source)
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(ref)
		hasher.combine(sellStatus)
		hasher.combine(buyStatus)
		hasher.combine(typeCode)
		hasher.combine(label)
		hasher.combine(optional: description)
		hasher.combine(optional: duration)
		hasher.combine(optional: finished)
		hasher.combine(optional: priceExclTax)
		hasher.combine(optional: priceInclTax)
		hasher.combine(optional: priceMinExclTax)
		hasher.combine(optional: priceMinInclTax)
		hasher.combine(optional: priceBaseType)
		hasher.combine(optional: priceLabel)
		hasher.combine(optional: taxRate)
		hasher.combine(optional: url)
		hasher.combine(optional: barcode)
		hasher.combine(optional: barcodeType)
		hasher.combine(optional: stockWarehouse)
		hasher.combine(optional: defaultWarehouseId)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrProduct else { return false }
		return ref == other.ref
		&& sellStatus == other.sellStatus
		&& buyStatus == other.buyStatus
		&& typeCode == other.typeCode
		&& label == other.label
		&& description == other.description
		&& duration == other.duration
		&& finished == other.finished
		&& priceExclTax == other.priceExclTax
		&& priceInclTax == other.priceInclTax
		&& priceMinExclTax == other.priceMinExclTax
		&& priceMinInclTax == other.priceMinInclTax
		&& priceBaseType == other.priceBaseType
		&& priceLabel == other.priceLabel
		&& taxRate == other.taxRate
		&& url == other.url
		&& barcode == other.barcode
		&& barcodeType == other.barcodeType
		&& stockWarehouse == other.stockWarehouse
		&& defaultWarehouseId == other.defaultWarehouseId
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotEmpty(ref, forKey: .ref)
		try container.encodeIfNotEmpty(sellStatus, forKey: .sellStatus)
		try container.encodeIfNotEmpty(buyStatus, forKey: .buyStatus)
		try container.encodeIfNotEmpty(typeCode, forKey: .typeCode)
		try container.encodeIfNotEmpty(label, forKey: .label)
		try container.encodeIfPresent(description, forKey: .description)
		try container.encodeIfPresent(duration, forKey: .duration)
		try container.encodeIfPresent(finished, forKey: .finished)
		try container.encodeIfPresent(priceExclTax, forKey: .priceExclTax)
		try container.encodeIfPresent(priceInclTax, forKey: .priceInclTax)
		try container.encodeIfPresent(priceMinExclTax, forKey: .priceMinExclTax)
		try container.encodeIfPresent(priceMinInclTax, forKey: .priceMinInclTax)
		try container.encodeIfPresent(priceBaseType, forKey: .priceBaseType)
		try container.encodeIfPresent(priceLabel, forKey: .priceLabel)
		try container.encodeIfPresent(taxRate, forKey: .taxRate)
		try container.encodeIfPresent(url, forKey: .url)
		try container.encodeIfPresent(barcode, forKey: .barcode)
		try container.encodeIfPresent(barcodeType, forKey: .barcodeType)
		try container.encodeIfPresent(defaultWarehouseId, forKey: .defaultWarehouseId)
		try super.encode(to: encoder)
	}

}
