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
/// Each product has a ``ref``, ``label``, sell/buy statuses, pricing and tax information,
/// and optional service duration, stock, lot, customs, dimension and accounting data.
///
/// Services set their duration with ``durationValue`` and ``durationUnit``.
/// Stock data (``realStock``, ``virtualStock`` and ``stockWarehouse``) needs the `stock` `lire` right:
/// ``realStock`` is always returned, while ``virtualStock`` and ``stockWarehouse`` are only
/// returned with `includestockdata=1`.
///
/// Read-only properties (``duration``, ``weightedAveragePrice``, ``realStock``, ``virtualStock``,
/// ``stockWarehouse`` and ``countryCode``) are decoded but never encoded, and aren't compared
/// by ``isEqual(to:)``, so a product stays equal to its encode/decode round trip.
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

	public var ref: String
	/// For sale status, Dolibarr's `status` (`tosell` column)
	///
	/// Products don't use the inherited ``statusCode``: their status is ``sellStatus`` and ``buyStatus``.
	public var sellStatus: String
	/// For purchase status, Dolibarr's `status_buy` (`tobuy` column)
	public var buyStatus: String
	public var typeCode: String
	public var label: String

	// Optional

	public var description: String?
	/// Service duration, e.g. `2h`, read-only
	///
	/// Dolibarr writes it from ``durationValue`` and ``durationUnit``, which are the properties to set.
	///
	/// - Mapped Dolibarr property: **duration**
	public var duration: String?
	public var finished: String?
	public var priceExclTax: String?
	public var priceInclTax: String?
	public var priceMinExclTax: String?
	public var priceMinInclTax: String?
	public var priceBaseType: String?
	public var priceLabel: String?
	public var taxRate: String?
	public var url: String?
	public var barcode: String?
	public var barcodeType: String?
	/// Stock per warehouse, read-only
	///
	/// Only returned with `includestockdata=1`.
	///
	/// - Mapped Dolibarr property: **stock_warehouse**
	public var stockWarehouse: DolibarrProductStockWarehouse?
	public var defaultWarehouseId: String?

	// General

	/// External reference, e.g. the product ID in another system
	///
	/// - Mapped Dolibarr property: **ref_ext**
	public var refExt: String?

	/// Unit ID, from the units dictionary (`c_units`)
	///
	/// - Mapped Dolibarr property: **fk_unit**
	public var unitId: String?

	/// Default bill of materials ID
	///
	/// Used by the **MRP** module.
	///
	/// - Mapped Dolibarr property: **fk_default_bom**
	public var defaultBomId: String?

	/// Default workstation ID
	///
	/// Used by the **Workstation** module.
	///
	/// - Mapped Dolibarr property: **fk_default_workstation**
	public var defaultWorkstationId: String?

	/// Whether stock is managed for the product: `1` managed, `0` not managed
	///
	/// Only returned by Dolibarr versions that support products without stock.
	///
	/// - Mapped Dolibarr property: **stockable_product**
	public var stockableProduct: String?

	// Services

	/// Service duration value, e.g. `2` for 2 hours
	///
	/// Dolibarr stores the duration as ``durationValue`` followed by ``durationUnit``: set both to change it.
	///
	/// - Mapped Dolibarr property: **duration_value**
	public var durationValue: String?

	/// Service duration unit: `i` minute, `h` hour, `d` day, `w` week, `m` month, `y` year
	///
	/// - Mapped Dolibarr property: **duration_unit**
	public var durationUnit: String?

	/// Whether a start and end date are mandatory on lines of the service: `1` mandatory, `0` optional
	///
	/// - Mapped Dolibarr property: **mandatory_period**
	public var mandatoryPeriod: String?

	// Prices and taxes

	/// Default VAT code, when several VAT rates share the same rate
	///
	/// - Mapped Dolibarr property: **default_vat_code**
	public var defaultVatCode: String?

	/// Local tax 1 rate
	///
	/// - Mapped Dolibarr property: **localtax1_tx**
	public var localTax1Rate: String?

	/// Local tax 1 type
	///
	/// - Mapped Dolibarr property: **localtax1_type**
	public var localTax1Type: String?

	/// Local tax 2 rate
	///
	/// - Mapped Dolibarr property: **localtax2_tx**
	public var localTax2Rate: String?

	/// Local tax 2 type
	///
	/// - Mapped Dolibarr property: **localtax2_type**
	public var localTax2Type: String?

	/// Cost price, used to compute margins
	///
	/// - Mapped Dolibarr property: **cost_price**
	public var costPrice: String?

	// Stock

	/// Stock limit for alerts
	///
	/// - Mapped Dolibarr property: **seuil_stock_alerte**
	public var stockAlertThreshold: String?

	/// Desired optimal stock
	///
	/// - Mapped Dolibarr property: **desiredstock**
	public var desiredStock: String?

	// Lots and serial numbers

	/// Lot or serial number tracking: `0` none, `1` lot, `2` serial number
	///
	/// Requires the **Lots/Serial numbers** module.
	///
	/// - Mapped Dolibarr property: **status_batch**
	public var batchStatus: String?

	/// Whether a sell-by or eat-by date is mandatory: `0` none, `1` sell-by, `2` eat-by, `3` both
	///
	/// - Mapped Dolibarr property: **sell_or_eat_by_mandatory**
	public var sellOrEatByMandatory: String?

	/// Numbering mask for the lot or serial numbers of the product
	///
	/// - Mapped Dolibarr property: **batch_mask**
	public var batchMask: String?

	// Customs and origin

	/// Customs code (HS code)
	///
	/// - Mapped Dolibarr property: **customcode**
	public var customsCode: String?

	/// Country of origin ID
	///
	/// - Mapped Dolibarr property: **country_id**
	public var countryId: String?

	/// State or province of origin ID
	///
	/// - Mapped Dolibarr property: **state_id**
	public var stateId: String?

	// Dimensions

	/// Weight
	///
	/// - Mapped Dolibarr property: **weight**
	public var weight: String?

	/// Weight unit scale, e.g. `0` kg, `-3` g, `3` t
	///
	/// - Mapped Dolibarr property: **weight_units**
	public var weightUnits: String?

	/// Length
	///
	/// - Mapped Dolibarr property: **length**
	public var length: String?

	/// Length unit scale, e.g. `0` m, `-2` cm, `-3` mm
	///
	/// - Mapped Dolibarr property: **length_units**
	public var lengthUnits: String?

	/// Width
	///
	/// - Mapped Dolibarr property: **width**
	public var width: String?

	/// Width unit scale, e.g. `0` m, `-2` cm, `-3` mm
	///
	/// Dolibarr sets it to ``lengthUnits`` when it creates or updates the product.
	///
	/// - Mapped Dolibarr property: **width_units**
	public var widthUnits: String?

	/// Height
	///
	/// - Mapped Dolibarr property: **height**
	public var height: String?

	/// Height unit scale, e.g. `0` m, `-2` cm, `-3` mm
	///
	/// Dolibarr sets it to ``lengthUnits`` when it creates or updates the product.
	///
	/// - Mapped Dolibarr property: **height_units**
	public var heightUnits: String?

	/// Surface
	///
	/// When empty, Dolibarr computes it from ``length`` and ``width``, and sets ``surfaceUnits``.
	///
	/// - Mapped Dolibarr property: **surface**
	public var surface: String?

	/// Surface unit scale, e.g. `0` m², `-4` cm²
	///
	/// - Mapped Dolibarr property: **surface_units**
	public var surfaceUnits: String?

	/// Volume
	///
	/// When empty, Dolibarr computes it from ``surface`` and ``height``, and sets ``volumeUnits``.
	///
	/// - Mapped Dolibarr property: **volume**
	public var volume: String?

	/// Volume unit scale, e.g. `0` m³, `-3` dm³ (litre)
	///
	/// - Mapped Dolibarr property: **volume_units**
	public var volumeUnits: String?

	/// Net measure, e.g. the net content of a package
	///
	/// - Mapped Dolibarr property: **net_measure**
	public var netMeasure: String?

	/// Net measure unit ID
	///
	/// - Mapped Dolibarr property: **net_measure_units**
	public var netMeasureUnits: String?

	// Accounting
	//
	// Unless the `ACCOUNTING_MANAGE_ZERO` option is on, Dolibarr strips trailing zeros
	// from the accounting accounts it stores, e.g. `706000` is returned as `706`.

	/// Accounting account for sales
	///
	/// - Mapped Dolibarr property: **accountancy_code_sell**
	public var accountancyCodeSell: String?

	/// Accounting account for sales within the EEC
	///
	/// - Mapped Dolibarr property: **accountancy_code_sell_intra**
	public var accountancyCodeSellIntra: String?

	/// Accounting account for sales for export
	///
	/// - Mapped Dolibarr property: **accountancy_code_sell_export**
	public var accountancyCodeSellExport: String?

	/// Accounting account for purchases
	///
	/// - Mapped Dolibarr property: **accountancy_code_buy**
	public var accountancyCodeBuy: String?

	/// Accounting account for purchases within the EEC
	///
	/// - Mapped Dolibarr property: **accountancy_code_buy_intra**
	public var accountancyCodeBuyIntra: String?

	/// Accounting account for imports
	///
	/// - Mapped Dolibarr property: **accountancy_code_buy_export**
	public var accountancyCodeBuyExport: String?

	// Read-only

	/// Weighted average price (PMP), computed by Dolibarr from stock movements, read-only
	///
	/// - Mapped Dolibarr property: **pmp**
	public var weightedAveragePrice: String?

	/// Physical stock, across all warehouses, read-only
	///
	/// The stored total, returned to users with the `stock` `lire` right, and recomputed with `includestockdata=1`.
	/// Never encoded: `PUT /products/{id}` refuses it, stock is changed with `POST /stockmovements`.
	///
	/// - Mapped Dolibarr property: **stock_reel**
	public var realStock: String?

	/// Virtual stock, the physical stock adjusted for open orders, read-only
	///
	/// Only returned with `includestockdata=1`.
	///
	/// - Mapped Dolibarr property: **stock_theorique**
	public var virtualStock: String?

	/// Country of origin code, e.g. `FR`, read-only: set ``countryId``
	///
	/// - Mapped Dolibarr property: **country_code**
	public var countryCode: String?

	// Computed

	public var type: ProductType {
		guard let type = ProductType.allProductTypes.first(where: { $0.code == typeCode }) else { return .unknown }
		return type
	}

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
		case refExt = "ref_ext"
		case unitId = "fk_unit"
		case defaultBomId = "fk_default_bom"
		case defaultWorkstationId = "fk_default_workstation"
		case stockableProduct = "stockable_product"
		case durationValue = "duration_value"
		case durationUnit = "duration_unit"
		case mandatoryPeriod = "mandatory_period"
		case defaultVatCode = "default_vat_code"
		case localTax1Rate = "localtax1_tx"
		case localTax1Type = "localtax1_type"
		case localTax2Rate = "localtax2_tx"
		case localTax2Type = "localtax2_type"
		case costPrice = "cost_price"
		case stockAlertThreshold = "seuil_stock_alerte"
		case desiredStock = "desiredstock"
		case batchStatus = "status_batch"
		case sellOrEatByMandatory = "sell_or_eat_by_mandatory"
		case batchMask = "batch_mask"
		case customsCode = "customcode"
		case countryId = "country_id"
		case stateId = "state_id"
		case weight
		case weightUnits = "weight_units"
		case length
		case lengthUnits = "length_units"
		case width
		case widthUnits = "width_units"
		case height
		case heightUnits = "height_units"
		case surface
		case surfaceUnits = "surface_units"
		case volume
		case volumeUnits = "volume_units"
		case netMeasure = "net_measure"
		case netMeasureUnits = "net_measure_units"
		case accountancyCodeSell = "accountancy_code_sell"
		case accountancyCodeSellIntra = "accountancy_code_sell_intra"
		case accountancyCodeSellExport = "accountancy_code_sell_export"
		case accountancyCodeBuy = "accountancy_code_buy"
		case accountancyCodeBuyIntra = "accountancy_code_buy_intra"
		case accountancyCodeBuyExport = "accountancy_code_buy_export"
		case weightedAveragePrice = "pmp"
		case realStock = "stock_reel"
		case virtualStock = "stock_theorique"
		case countryCode = "country_code"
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
		refExt: String? = nil,
		unitId: String? = nil,
		defaultBomId: String? = nil,
		defaultWorkstationId: String? = nil,
		stockableProduct: String? = nil,
		durationValue: String? = nil,
		durationUnit: String? = nil,
		mandatoryPeriod: String? = nil,
		defaultVatCode: String? = nil,
		localTax1Rate: String? = nil,
		localTax1Type: String? = nil,
		localTax2Rate: String? = nil,
		localTax2Type: String? = nil,
		costPrice: String? = nil,
		stockAlertThreshold: String? = nil,
		desiredStock: String? = nil,
		batchStatus: String? = nil,
		sellOrEatByMandatory: String? = nil,
		batchMask: String? = nil,
		customsCode: String? = nil,
		countryId: String? = nil,
		stateId: String? = nil,
		weight: String? = nil,
		weightUnits: String? = nil,
		length: String? = nil,
		lengthUnits: String? = nil,
		width: String? = nil,
		widthUnits: String? = nil,
		height: String? = nil,
		heightUnits: String? = nil,
		surface: String? = nil,
		surfaceUnits: String? = nil,
		volume: String? = nil,
		volumeUnits: String? = nil,
		netMeasure: String? = nil,
		netMeasureUnits: String? = nil,
		accountancyCodeSell: String? = nil,
		accountancyCodeSellIntra: String? = nil,
		accountancyCodeSellExport: String? = nil,
		accountancyCodeBuy: String? = nil,
		accountancyCodeBuyIntra: String? = nil,
		accountancyCodeBuyExport: String? = nil,
		weightedAveragePrice: String? = nil,
		realStock: String? = nil,
		virtualStock: String? = nil,
		countryCode: String? = nil,
		id: String = "",
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil,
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
		self.refExt = refExt
		self.unitId = unitId
		self.defaultBomId = defaultBomId
		self.defaultWorkstationId = defaultWorkstationId
		self.stockableProduct = stockableProduct
		self.durationValue = durationValue
		self.durationUnit = durationUnit
		self.mandatoryPeriod = mandatoryPeriod
		self.defaultVatCode = defaultVatCode
		self.localTax1Rate = localTax1Rate
		self.localTax1Type = localTax1Type
		self.localTax2Rate = localTax2Rate
		self.localTax2Type = localTax2Type
		self.costPrice = costPrice
		self.stockAlertThreshold = stockAlertThreshold
		self.desiredStock = desiredStock
		self.batchStatus = batchStatus
		self.sellOrEatByMandatory = sellOrEatByMandatory
		self.batchMask = batchMask
		self.customsCode = customsCode
		self.countryId = countryId
		self.stateId = stateId
		self.weight = weight
		self.weightUnits = weightUnits
		self.length = length
		self.lengthUnits = lengthUnits
		self.width = width
		self.widthUnits = widthUnits
		self.height = height
		self.heightUnits = heightUnits
		self.surface = surface
		self.surfaceUnits = surfaceUnits
		self.volume = volume
		self.volumeUnits = volumeUnits
		self.netMeasure = netMeasure
		self.netMeasureUnits = netMeasureUnits
		self.accountancyCodeSell = accountancyCodeSell
		self.accountancyCodeSellIntra = accountancyCodeSellIntra
		self.accountancyCodeSellExport = accountancyCodeSellExport
		self.accountancyCodeBuy = accountancyCodeBuy
		self.accountancyCodeBuyIntra = accountancyCodeBuyIntra
		self.accountancyCodeBuyExport = accountancyCodeBuyExport
		self.weightedAveragePrice = weightedAveragePrice
		self.realStock = realStock
		self.virtualStock = virtualStock
		self.countryCode = countryCode
		super.init(id: id, arrayOptions: arrayOptions, notePublic: notePublic, notePrivate: notePrivate)
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.ref = try container.decode(String.self, forKey: .ref)
			self.sellStatus = try container.decode(String.self, forKey: .sellStatus)
			self.buyStatus = try container.decode(String.self, forKey: .buyStatus)
			self.typeCode = try container.decode(String.self, forKey: .typeCode)
			self.label = try container.decode(String.self, forKey: .label)
			self.description = try container.decodeIfPresent(String.self, forKey: .description)
			self.duration = try container.decodeIfPresent(String.self, forKey: .duration)
			self.finished = try container.decodeIfPresent(String.self, forKey: .finished)
			self.priceExclTax = try container.decodeIfPresent(String.self, forKey: .priceExclTax)
			self.priceInclTax = try container.decodeIfPresent(String.self, forKey: .priceInclTax)
			self.priceMinExclTax = try container.decodeIfPresent(String.self, forKey: .priceMinExclTax)
			self.priceMinInclTax = try container.decodeIfPresent(String.self, forKey: .priceMinInclTax)
			self.priceBaseType = try container.decodeIfPresent(String.self, forKey: .priceBaseType)
			self.priceLabel = try container.decodeIfPresent(String.self, forKey: .priceLabel)
			self.taxRate = try container.decodeIfPresent(String.self, forKey: .taxRate)
			self.url = try container.decodeIfPresent(String.self, forKey: .url)
			self.barcode = try container.decodeIfPresent(String.self, forKey: .barcode)
			self.barcodeType = try container.decodeIfPresent(String.self, forKey: .barcodeType)
			if let productStock = try? container.decode(DolibarrProductStockWarehouse.self, forKey: .stockWarehouse) {
				self.stockWarehouse = productStock
			} else {
				self.stockWarehouse = nil
			}
			self.defaultWarehouseId = try container.decodeIfPresent(String.self, forKey: .defaultWarehouseId)
			self.refExt = try container.decodeIfPresent(String.self, forKey: .refExt)
			self.unitId = try container.decodeIfPresent(String.self, forKey: .unitId)
			self.defaultBomId = try container.decodeIfPresent(String.self, forKey: .defaultBomId)
			self.defaultWorkstationId = try container.decodeIfPresent(String.self, forKey: .defaultWorkstationId)
			self.stockableProduct = try container.decodeIfPresent(String.self, forKey: .stockableProduct)
			self.durationValue = try container.decodeIfPresent(MultiType.self, forKey: .durationValue)?.stringValue
			self.durationUnit = try container.decodeIfPresent(String.self, forKey: .durationUnit)
			self.mandatoryPeriod = try container.decodeIfPresent(String.self, forKey: .mandatoryPeriod)
			self.defaultVatCode = try container.decodeIfPresent(String.self, forKey: .defaultVatCode)
			self.localTax1Rate = try container.decodeIfPresent(String.self, forKey: .localTax1Rate)
			self.localTax1Type = try container.decodeIfPresent(String.self, forKey: .localTax1Type)
			self.localTax2Rate = try container.decodeIfPresent(String.self, forKey: .localTax2Rate)
			self.localTax2Type = try container.decodeIfPresent(String.self, forKey: .localTax2Type)
			self.costPrice = try container.decodeIfPresent(MultiType.self, forKey: .costPrice)?.stringValue
			self.stockAlertThreshold = try container.decodeIfPresent(String.self, forKey: .stockAlertThreshold)
			self.desiredStock = try container.decodeIfPresent(String.self, forKey: .desiredStock)
			self.batchStatus = try container.decodeIfPresent(String.self, forKey: .batchStatus)
			self.sellOrEatByMandatory = try container.decodeIfPresent(String.self, forKey: .sellOrEatByMandatory)
			self.batchMask = try container.decodeIfPresent(String.self, forKey: .batchMask)
			self.customsCode = try container.decodeIfPresent(String.self, forKey: .customsCode)
			self.countryId = try container.decodeIfPresent(String.self, forKey: .countryId)
			self.stateId = try container.decodeIfPresent(String.self, forKey: .stateId)
			self.weight = try container.decodeIfPresent(String.self, forKey: .weight)
			self.weightUnits = try container.decodeIfPresent(MultiType.self, forKey: .weightUnits)?.stringValue
			self.length = try container.decodeIfPresent(String.self, forKey: .length)
			self.lengthUnits = try container.decodeIfPresent(MultiType.self, forKey: .lengthUnits)?.stringValue
			self.width = try container.decodeIfPresent(String.self, forKey: .width)
			self.widthUnits = try container.decodeIfPresent(MultiType.self, forKey: .widthUnits)?.stringValue
			self.height = try container.decodeIfPresent(String.self, forKey: .height)
			self.heightUnits = try container.decodeIfPresent(MultiType.self, forKey: .heightUnits)?.stringValue
			self.surface = try container.decodeIfPresent(String.self, forKey: .surface)
			self.surfaceUnits = try container.decodeIfPresent(MultiType.self, forKey: .surfaceUnits)?.stringValue
			self.volume = try container.decodeIfPresent(String.self, forKey: .volume)
			self.volumeUnits = try container.decodeIfPresent(MultiType.self, forKey: .volumeUnits)?.stringValue
			self.netMeasure = try container.decodeIfPresent(String.self, forKey: .netMeasure)
			self.netMeasureUnits = try container.decodeIfPresent(String.self, forKey: .netMeasureUnits)
			self.accountancyCodeSell = try container.decodeIfPresent(String.self, forKey: .accountancyCodeSell)
			self.accountancyCodeSellIntra = try container.decodeIfPresent(String.self, forKey: .accountancyCodeSellIntra)
			self.accountancyCodeSellExport = try container.decodeIfPresent(String.self, forKey: .accountancyCodeSellExport)
			self.accountancyCodeBuy = try container.decodeIfPresent(String.self, forKey: .accountancyCodeBuy)
			self.accountancyCodeBuyIntra = try container.decodeIfPresent(String.self, forKey: .accountancyCodeBuyIntra)
			self.accountancyCodeBuyExport = try container.decodeIfPresent(String.self, forKey: .accountancyCodeBuyExport)
			self.weightedAveragePrice = try container.decodeIfPresent(String.self, forKey: .weightedAveragePrice)
			self.realStock = try container.decodeIfPresent(MultiType.self, forKey: .realStock)?.stringValue
			self.virtualStock = try container.decodeIfPresent(MultiType.self, forKey: .virtualStock)?.stringValue
			self.countryCode = try container.decodeIfPresent(String.self, forKey: .countryCode)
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
        self.refExt = source.refExt
        self.unitId = source.unitId
        self.defaultBomId = source.defaultBomId
        self.defaultWorkstationId = source.defaultWorkstationId
        self.stockableProduct = source.stockableProduct
        self.durationValue = source.durationValue
        self.durationUnit = source.durationUnit
        self.mandatoryPeriod = source.mandatoryPeriod
        self.defaultVatCode = source.defaultVatCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax1Type = source.localTax1Type
        self.localTax2Rate = source.localTax2Rate
        self.localTax2Type = source.localTax2Type
        self.costPrice = source.costPrice
        self.stockAlertThreshold = source.stockAlertThreshold
        self.desiredStock = source.desiredStock
        self.batchStatus = source.batchStatus
        self.sellOrEatByMandatory = source.sellOrEatByMandatory
        self.batchMask = source.batchMask
        self.customsCode = source.customsCode
        self.countryId = source.countryId
        self.stateId = source.stateId
        self.weight = source.weight
        self.weightUnits = source.weightUnits
        self.length = source.length
        self.lengthUnits = source.lengthUnits
        self.width = source.width
        self.widthUnits = source.widthUnits
        self.height = source.height
        self.heightUnits = source.heightUnits
        self.surface = source.surface
        self.surfaceUnits = source.surfaceUnits
        self.volume = source.volume
        self.volumeUnits = source.volumeUnits
        self.netMeasure = source.netMeasure
        self.netMeasureUnits = source.netMeasureUnits
        self.accountancyCodeSell = source.accountancyCodeSell
        self.accountancyCodeSellIntra = source.accountancyCodeSellIntra
        self.accountancyCodeSellExport = source.accountancyCodeSellExport
        self.accountancyCodeBuy = source.accountancyCodeBuy
        self.accountancyCodeBuyIntra = source.accountancyCodeBuyIntra
        self.accountancyCodeBuyExport = source.accountancyCodeBuyExport
        self.weightedAveragePrice = source.weightedAveragePrice
        self.realStock = source.realStock
        self.virtualStock = source.virtualStock
        self.countryCode = source.countryCode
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
        self.refExt = source.refExt
        self.unitId = source.unitId
        self.defaultBomId = source.defaultBomId
        self.defaultWorkstationId = source.defaultWorkstationId
        self.stockableProduct = source.stockableProduct
        self.durationValue = source.durationValue
        self.durationUnit = source.durationUnit
        self.mandatoryPeriod = source.mandatoryPeriod
        self.defaultVatCode = source.defaultVatCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax1Type = source.localTax1Type
        self.localTax2Rate = source.localTax2Rate
        self.localTax2Type = source.localTax2Type
        self.costPrice = source.costPrice
        self.stockAlertThreshold = source.stockAlertThreshold
        self.desiredStock = source.desiredStock
        self.batchStatus = source.batchStatus
        self.sellOrEatByMandatory = source.sellOrEatByMandatory
        self.batchMask = source.batchMask
        self.customsCode = source.customsCode
        self.countryId = source.countryId
        self.stateId = source.stateId
        self.weight = source.weight
        self.weightUnits = source.weightUnits
        self.length = source.length
        self.lengthUnits = source.lengthUnits
        self.width = source.width
        self.widthUnits = source.widthUnits
        self.height = source.height
        self.heightUnits = source.heightUnits
        self.surface = source.surface
        self.surfaceUnits = source.surfaceUnits
        self.volume = source.volume
        self.volumeUnits = source.volumeUnits
        self.netMeasure = source.netMeasure
        self.netMeasureUnits = source.netMeasureUnits
        self.accountancyCodeSell = source.accountancyCodeSell
        self.accountancyCodeSellIntra = source.accountancyCodeSellIntra
        self.accountancyCodeSellExport = source.accountancyCodeSellExport
        self.accountancyCodeBuy = source.accountancyCodeBuy
        self.accountancyCodeBuyIntra = source.accountancyCodeBuyIntra
        self.accountancyCodeBuyExport = source.accountancyCodeBuyExport
        self.weightedAveragePrice = source.weightedAveragePrice
        self.realStock = source.realStock
        self.virtualStock = source.virtualStock
        self.countryCode = source.countryCode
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
		hasher.combine(optional: defaultWarehouseId)
		hasher.combine(optional: refExt)
		hasher.combine(optional: unitId)
		hasher.combine(optional: defaultBomId)
		hasher.combine(optional: defaultWorkstationId)
		hasher.combine(optional: stockableProduct)
		hasher.combine(optional: durationValue)
		hasher.combine(optional: durationUnit)
		hasher.combine(optional: mandatoryPeriod)
		hasher.combine(optional: defaultVatCode)
		hasher.combine(optional: localTax1Rate)
		hasher.combine(optional: localTax1Type)
		hasher.combine(optional: localTax2Rate)
		hasher.combine(optional: localTax2Type)
		hasher.combine(optional: costPrice)
		hasher.combine(optional: stockAlertThreshold)
		hasher.combine(optional: desiredStock)
		hasher.combine(optional: batchStatus)
		hasher.combine(optional: sellOrEatByMandatory)
		hasher.combine(optional: batchMask)
		hasher.combine(optional: customsCode)
		hasher.combine(optional: countryId)
		hasher.combine(optional: stateId)
		hasher.combine(optional: weight)
		hasher.combine(optional: weightUnits)
		hasher.combine(optional: length)
		hasher.combine(optional: lengthUnits)
		hasher.combine(optional: width)
		hasher.combine(optional: widthUnits)
		hasher.combine(optional: height)
		hasher.combine(optional: heightUnits)
		hasher.combine(optional: surface)
		hasher.combine(optional: surfaceUnits)
		hasher.combine(optional: volume)
		hasher.combine(optional: volumeUnits)
		hasher.combine(optional: netMeasure)
		hasher.combine(optional: netMeasureUnits)
		hasher.combine(optional: accountancyCodeSell)
		hasher.combine(optional: accountancyCodeSellIntra)
		hasher.combine(optional: accountancyCodeSellExport)
		hasher.combine(optional: accountancyCodeBuy)
		hasher.combine(optional: accountancyCodeBuyIntra)
		hasher.combine(optional: accountancyCodeBuyExport)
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
		&& defaultWarehouseId == other.defaultWarehouseId
		&& refExt == other.refExt
		&& unitId == other.unitId
		&& defaultBomId == other.defaultBomId
		&& defaultWorkstationId == other.defaultWorkstationId
		&& stockableProduct == other.stockableProduct
		&& durationValue == other.durationValue
		&& durationUnit == other.durationUnit
		&& mandatoryPeriod == other.mandatoryPeriod
		&& defaultVatCode == other.defaultVatCode
		&& localTax1Rate == other.localTax1Rate
		&& localTax1Type == other.localTax1Type
		&& localTax2Rate == other.localTax2Rate
		&& localTax2Type == other.localTax2Type
		&& costPrice == other.costPrice
		&& stockAlertThreshold == other.stockAlertThreshold
		&& desiredStock == other.desiredStock
		&& batchStatus == other.batchStatus
		&& sellOrEatByMandatory == other.sellOrEatByMandatory
		&& batchMask == other.batchMask
		&& customsCode == other.customsCode
		&& countryId == other.countryId
		&& stateId == other.stateId
		&& weight == other.weight
		&& weightUnits == other.weightUnits
		&& length == other.length
		&& lengthUnits == other.lengthUnits
		&& width == other.width
		&& widthUnits == other.widthUnits
		&& height == other.height
		&& heightUnits == other.heightUnits
		&& surface == other.surface
		&& surfaceUnits == other.surfaceUnits
		&& volume == other.volume
		&& volumeUnits == other.volumeUnits
		&& netMeasure == other.netMeasure
		&& netMeasureUnits == other.netMeasureUnits
		&& accountancyCodeSell == other.accountancyCodeSell
		&& accountancyCodeSellIntra == other.accountancyCodeSellIntra
		&& accountancyCodeSellExport == other.accountancyCodeSellExport
		&& accountancyCodeBuy == other.accountancyCodeBuy
		&& accountancyCodeBuyIntra == other.accountancyCodeBuyIntra
		&& accountancyCodeBuyExport == other.accountancyCodeBuyExport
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
		try container.encodeIfPresent(refExt, forKey: .refExt)
		try container.encodeIfPresent(unitId, forKey: .unitId)
		try container.encodeIfPresent(defaultBomId, forKey: .defaultBomId)
		try container.encodeIfPresent(defaultWorkstationId, forKey: .defaultWorkstationId)
		try container.encodeIfPresent(stockableProduct, forKey: .stockableProduct)
		try container.encodeIfPresent(durationValue, forKey: .durationValue)
		try container.encodeIfPresent(durationUnit, forKey: .durationUnit)
		try container.encodeIfPresent(mandatoryPeriod, forKey: .mandatoryPeriod)
		try container.encodeIfPresent(defaultVatCode, forKey: .defaultVatCode)
		try container.encodeIfPresent(localTax1Rate, forKey: .localTax1Rate)
		try container.encodeIfPresent(localTax1Type, forKey: .localTax1Type)
		try container.encodeIfPresent(localTax2Rate, forKey: .localTax2Rate)
		try container.encodeIfPresent(localTax2Type, forKey: .localTax2Type)
		try container.encodeIfPresent(costPrice, forKey: .costPrice)
		try container.encodeIfPresent(stockAlertThreshold, forKey: .stockAlertThreshold)
		try container.encodeIfPresent(desiredStock, forKey: .desiredStock)
		try container.encodeIfPresent(batchStatus, forKey: .batchStatus)
		try container.encodeIfPresent(sellOrEatByMandatory, forKey: .sellOrEatByMandatory)
		try container.encodeIfPresent(batchMask, forKey: .batchMask)
		try container.encodeIfPresent(customsCode, forKey: .customsCode)
		try container.encodeIfPresent(countryId, forKey: .countryId)
		try container.encodeIfPresent(stateId, forKey: .stateId)
		try container.encodeIfPresent(weight, forKey: .weight)
		try container.encodeIfPresent(weightUnits, forKey: .weightUnits)
		try container.encodeIfPresent(length, forKey: .length)
		try container.encodeIfPresent(lengthUnits, forKey: .lengthUnits)
		try container.encodeIfPresent(width, forKey: .width)
		try container.encodeIfPresent(widthUnits, forKey: .widthUnits)
		try container.encodeIfPresent(height, forKey: .height)
		try container.encodeIfPresent(heightUnits, forKey: .heightUnits)
		try container.encodeIfPresent(surface, forKey: .surface)
		try container.encodeIfPresent(surfaceUnits, forKey: .surfaceUnits)
		try container.encodeIfPresent(volume, forKey: .volume)
		try container.encodeIfPresent(volumeUnits, forKey: .volumeUnits)
		try container.encodeIfPresent(netMeasure, forKey: .netMeasure)
		try container.encodeIfPresent(netMeasureUnits, forKey: .netMeasureUnits)
		try container.encodeIfPresent(accountancyCodeSell, forKey: .accountancyCodeSell)
		try container.encodeIfPresent(accountancyCodeSellIntra, forKey: .accountancyCodeSellIntra)
		try container.encodeIfPresent(accountancyCodeSellExport, forKey: .accountancyCodeSellExport)
		try container.encodeIfPresent(accountancyCodeBuy, forKey: .accountancyCodeBuy)
		try container.encodeIfPresent(accountancyCodeBuyIntra, forKey: .accountancyCodeBuyIntra)
		try container.encodeIfPresent(accountancyCodeBuyExport, forKey: .accountancyCodeBuyExport)
		try super.encode(to: encoder)
	}

}
