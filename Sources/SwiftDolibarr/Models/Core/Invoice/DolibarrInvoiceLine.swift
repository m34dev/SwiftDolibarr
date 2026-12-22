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
//  DolibarrInvoiceLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 18/02/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single line item within a Dolibarr invoice.
///
/// Each line references its parent invoice via ``invoiceId`` and inherits
/// pricing, tax, and product details from ``CommonCommercialTransactionObjectLine``.
///
/// ## Writing lines
///
/// The same encoded body works with the lines of `POST /invoices`, `POST /invoices/{id}/lines`
/// and `PUT /invoices/{id}/lines/{lineid}`.
///
/// `PUT /invoices/{id}/lines/{lineid}` resets most fields missing from the body, such as the product type, service
/// dates, unit and progress, so send the whole line, as fetched and then edited, rather than only the changed fields.
///
/// Dolibarr computes the totals, margins and multicurrency amounts, and fills in the product details:
/// these read-only fields are never encoded.
///
/// - Note: Requires the **Facture** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrInvoice``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrInvoiceLine: CommonCommercialTransactionObjectLine {

	// MARK: - Properties

	/// Associated invoice ID
	///
	/// - Mapped Dolibarr property: **fk_facture**
	public var invoiceId: String

	// Optional

	/// Line custom label
	///
	/// - Mapped Dolibarr property: **label**
	///
	/// - Note: Deprecated in Dolibarr, which uses the description instead.
	public var label: String?

	/// Line external reference
	///
	/// - Mapped Dolibarr property: **ref_ext**
	public var refExt: String?

	/// Line product type code: `0` for a product, `1` for a service, `9` for a title or subtotal line
	///
	/// - Mapped Dolibarr property: **product_type**
	///
	/// - Note: When adding a line, Dolibarr uses the product's own type if ``productId`` is set, and this code for a free line.
	public var productTypeCode: String?

	/// Service start date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_start**
	public var dateStart: Int?

	/// Service end date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_end**
	public var dateEnd: Int?

	/// Unit ID, with the units option of the **Products** module
	///
	/// - Mapped Dolibarr property: **fk_unit**
	public var unitId: String?

	/// Parent line ID, for a line that belongs to another one
	///
	/// - Mapped Dolibarr property: **fk_parent_line**
	public var parentLineId: String?

	/// Line information bits: `0` for a normal line, `1` when the VAT is non-recoverable (NPR)
	///
	/// - Mapped Dolibarr property: **info_bits**
	public var infoBits: String?

	/// Code of the VAT rate, from the VAT rates dictionary
	///
	/// - Mapped Dolibarr property: **vat_src_code**
	///
	/// - Note: Only read with the lines of `POST /invoices`: the line routes ignore it, and `PUT` clears it.
	///   They only take the code from the tax rate, in the form `20 (CODE)`.
	public var vatSourceCode: String?

	/// Line local tax 1 rate
	///
	/// - Mapped Dolibarr property: **localtax1_tx**
	public var localTax1Rate: String?

	/// Line local tax 2 rate
	///
	/// - Mapped Dolibarr property: **localtax2_tx**
	public var localTax2Rate: String?

	/// Fixed discount ID, for a line made from a customer's absolute discount
	///
	/// - Mapped Dolibarr property: **fk_remise_except**
	///
	/// - Note: Only saved when adding the line. Dolibarr refuses a discount already used on another invoice.
	public var discountId: String?

	/// Supplier price ID the buying price comes from
	///
	/// - Mapped Dolibarr property: **fk_fournprice**
	public var supplierPriceId: String?

	/// Unit buying price excluding tax, used to compute the margins
	///
	/// - Mapped Dolibarr property: **pa_ht**
	public var buyPriceExclTax: String?

	/// Line progress percentage, for situation invoices
	///
	/// - Mapped Dolibarr property: **situation_percent**
	///
	/// - Note: Dolibarr multiplies the line totals by this percentage, and uses `100` when it is not sent.
	public var situationPercent: String?

	/// Line ID in the previous situation invoice
	///
	/// - Mapped Dolibarr property: **fk_prev_id**
	///
	/// - Note: Only saved when adding the line.
	public var previousLineId: String?

	/// Line total of local tax 1
	///
	/// - Mapped Dolibarr property: **total_localtax1**
	///
	/// - Note: Read-only, never encoded.
	public var totalLocalTax1: String?

	/// Line total of local tax 2
	///
	/// - Mapped Dolibarr property: **total_localtax2**
	///
	/// - Note: Read-only, never encoded.
	public var totalLocalTax2: String?

	/// Line margin rate percentage, relative to the buying price
	///
	/// - Mapped Dolibarr property: **marge_tx**
	///
	/// - Note: Read-only, never encoded.
	public var marginRate: String?

	/// Line mark rate percentage, relative to the selling price
	///
	/// - Mapped Dolibarr property: **marque_tx**
	///
	/// - Note: Read-only, never encoded.
	public var markRate: String?

	/// Line unit price excluding tax, in the invoice currency
	///
	/// - Mapped Dolibarr property: **multicurrency_subprice**
	///
	/// - Note: Read-only, never encoded. Dolibarr computes it from ``unitPriceExclTax`` and the invoice's exchange rate.
	public var multicurrencyUnitPriceExclTax: String?

	/// Line total amount excluding tax, in the invoice currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ht**
	///
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalExclTax: String?

	/// Line total tax amount, in the invoice currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_tva**
	///
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalTax: String?

	/// Line total amount including tax, in the invoice currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ttc**
	///
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalInclTax: String?

	/// Associated product description
	///
	/// - Mapped Dolibarr property: **product_desc**
	///
	/// - Note: Read-only, never encoded.
	public var productDescription: String?

	/// Associated product barcode (Dolibarr v19+)
	///
	/// - Mapped Dolibarr property: **product_barcode**
	///
	/// - Note: Read-only, never encoded.
	public var productBarcode: String?

	/// Lot or serial number sold (Dolibarr v19+)
	///
	/// - Mapped Dolibarr property: **batch**
	///
	/// - Note: Read-only, never encoded.
	public var batch: String?

	/// Warehouse ID the product was taken from (Dolibarr v19+)
	///
	/// - Mapped Dolibarr property: **fk_warehouse**
	///
	/// - Note: Read-only, never encoded.
	public var warehouseId: String?

	// Computed

	/// Associated product type, `unknown` for a title or subtotal line
	public var productType: ProductType? {
		guard let productTypeCode else { return nil }
		return ProductType.allProductTypes.first(where: { $0.code == productTypeCode }) ?? .unknown
	}

	/// Service start date
	public var dateStarted: Date? {
		guard let dateStart, dateStart > 0 else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dateStart))
	}

	/// Service end date
	public var dateEnded: Date? {
		guard let dateEnd, dateEnd > 0 else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dateEnd))
	}

	/// Unit buying price excluding tax as a number, `nil` when unset or the value can't be parsed
	public var buyPriceExclTaxValue: Double? {
		buyPriceExclTax.flatMap(Double.init)
	}

	/// Line progress percentage as a number, `nil` when unset or the value can't be parsed
	public var situationPercentValue: Double? {
		situationPercent.flatMap(Double.init)
	}

	/// Line total of local tax 1 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax1Value: Double? {
		totalLocalTax1.flatMap(Double.init)
	}

	/// Line total of local tax 2 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax2Value: Double? {
		totalLocalTax2.flatMap(Double.init)
	}

	/// Line margin rate percentage as a number, `nil` when unset or the value can't be parsed
	public var marginRateValue: Double? {
		marginRate.flatMap(Double.init)
	}

	/// Line mark rate percentage as a number, `nil` when unset or the value can't be parsed
	public var markRateValue: Double? {
		markRate.flatMap(Double.init)
	}

	/// Line unit price excluding tax in the invoice currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyUnitPriceExclTaxValue: Double? {
		multicurrencyUnitPriceExclTax.flatMap(Double.init)
	}

	/// Line total amount excluding tax in the invoice currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalExclTaxValue: Double? {
		multicurrencyTotalExclTax.flatMap(Double.init)
	}

	/// Line total tax amount in the invoice currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalTaxValue: Double? {
		multicurrencyTotalTax.flatMap(Double.init)
	}

	/// Line total amount including tax in the invoice currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalInclTaxValue: Double? {
		multicurrencyTotalInclTax.flatMap(Double.init)
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case invoiceId = "fk_facture"
		case label
		case refExt = "ref_ext"
		case productTypeCode = "product_type"
		case dateStart = "date_start"
		case dateEnd = "date_end"
		case unitId = "fk_unit"
		case parentLineId = "fk_parent_line"
		case infoBits = "info_bits"
		case vatSourceCode = "vat_src_code"
		case localTax1Rate = "localtax1_tx"
		case localTax2Rate = "localtax2_tx"
		case discountId = "fk_remise_except"
		case supplierPriceId = "fk_fournprice"
		case buyPriceExclTax = "pa_ht"
		case situationPercent = "situation_percent"
		case previousLineId = "fk_prev_id"
		case totalLocalTax1 = "total_localtax1"
		case totalLocalTax2 = "total_localtax2"
		case marginRate = "marge_tx"
		case markRate = "marque_tx"
		case multicurrencyUnitPriceExclTax = "multicurrency_subprice"
		case multicurrencyTotalExclTax = "multicurrency_total_ht"
		case multicurrencyTotalTax = "multicurrency_total_tva"
		case multicurrencyTotalInclTax = "multicurrency_total_ttc"
		case productDescription = "product_desc"
		case productBarcode = "product_barcode"
		case batch
		case warehouseId = "fk_warehouse"
	}

	// MARK: - Inits

	public init(
		invoiceId: String = "",
		label: String? = nil,
		refExt: String? = nil,
		productTypeCode: String? = nil,
		dateStart: Int? = nil,
		dateEnd: Int? = nil,
		unitId: String? = nil,
		parentLineId: String? = nil,
		infoBits: String? = nil,
		vatSourceCode: String? = nil,
		localTax1Rate: String? = nil,
		localTax2Rate: String? = nil,
		discountId: String? = nil,
		supplierPriceId: String? = nil,
		buyPriceExclTax: String? = nil,
		situationPercent: String? = nil,
		previousLineId: String? = nil,
		totalLocalTax1: String? = nil,
		totalLocalTax2: String? = nil,
		marginRate: String? = nil,
		markRate: String? = nil,
		multicurrencyUnitPriceExclTax: String? = nil,
		multicurrencyTotalExclTax: String? = nil,
		multicurrencyTotalTax: String? = nil,
		multicurrencyTotalInclTax: String? = nil,
		productDescription: String? = nil,
		productBarcode: String? = nil,
		batch: String? = nil,
		warehouseId: String? = nil,
		specialCode: String = "0",
		taxRate: String = "0.0",
		unitPriceExclTax: String = "0.0",
		unitPriceInclTax: String = "0.0",
		discountRate: String = "0.0",
		totalExclTax: String = "0.0",
		totalInclTax: String = "0.0",
		totalTax: String = "0.0",
		productId: String? = nil,
		productRef: String? = nil,
		productLabel: String? = nil,
		quantity: String? = nil,
		description: String? = nil,
		id: String = "",
		rang: String = "",
	) {
		self.invoiceId = invoiceId
		self.label = label
		self.refExt = refExt
		self.productTypeCode = productTypeCode
		self.dateStart = dateStart
		self.dateEnd = dateEnd
		self.unitId = unitId
		self.parentLineId = parentLineId
		self.infoBits = infoBits
		self.vatSourceCode = vatSourceCode
		self.localTax1Rate = localTax1Rate
		self.localTax2Rate = localTax2Rate
		self.discountId = discountId
		self.supplierPriceId = supplierPriceId
		self.buyPriceExclTax = buyPriceExclTax
		self.situationPercent = situationPercent
		self.previousLineId = previousLineId
		self.totalLocalTax1 = totalLocalTax1
		self.totalLocalTax2 = totalLocalTax2
		self.marginRate = marginRate
		self.markRate = markRate
		self.multicurrencyUnitPriceExclTax = multicurrencyUnitPriceExclTax
		self.multicurrencyTotalExclTax = multicurrencyTotalExclTax
		self.multicurrencyTotalTax = multicurrencyTotalTax
		self.multicurrencyTotalInclTax = multicurrencyTotalInclTax
		self.productDescription = productDescription
		self.productBarcode = productBarcode
		self.batch = batch
		self.warehouseId = warehouseId
		super.init(
			specialCode: specialCode,
			taxRate: taxRate,
			unitPriceExclTax: unitPriceExclTax,
			discountRate: discountRate,
			totalExclTax: totalExclTax,
			totalInclTax: totalInclTax,
			totalTax: totalTax,
			productId: productId,
			productRef: productRef,
			productLabel: productLabel,
			quantity: quantity,
			description: description,
			unitPriceInclTax: unitPriceInclTax,
			id: id,
			rang: rang,
		)
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			invoiceId = try container.decode(String.self, forKey: .invoiceId)
			label = try container.decodeNonEmptyStringIfPresent(forKey: .label)
			refExt = try container.decodeNonEmptyStringIfPresent(forKey: .refExt)
			productTypeCode = try container.decodeNonEmptyStringIfPresent(forKey: .productTypeCode)
			dateStart = try container.decodeTimestampIfPresent(forKey: .dateStart)
			dateEnd = try container.decodeTimestampIfPresent(forKey: .dateEnd)
			unitId = try container.decodeIdIfPresent(forKey: .unitId)
			parentLineId = try container.decodeIdIfPresent(forKey: .parentLineId)
			infoBits = try container.decodeNonEmptyStringIfPresent(forKey: .infoBits)
			vatSourceCode = try container.decodeNonEmptyStringIfPresent(forKey: .vatSourceCode)
			localTax1Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax1Rate)
			localTax2Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax2Rate)
			discountId = try container.decodeIdIfPresent(forKey: .discountId)
			supplierPriceId = try container.decodeIdIfPresent(forKey: .supplierPriceId)
			buyPriceExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .buyPriceExclTax)
			situationPercent = try container.decodeNonEmptyStringIfPresent(forKey: .situationPercent)
			previousLineId = try container.decodeIdIfPresent(forKey: .previousLineId)
			totalLocalTax1 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax1)
			totalLocalTax2 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax2)
			marginRate = try container.decodeNonEmptyStringIfPresent(forKey: .marginRate)
			markRate = try container.decodeNonEmptyStringIfPresent(forKey: .markRate)
			multicurrencyUnitPriceExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyUnitPriceExclTax)
			multicurrencyTotalExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalExclTax)
			multicurrencyTotalTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalTax)
			multicurrencyTotalInclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalInclTax)
			productDescription = try container.decodeNonEmptyStringIfPresent(forKey: .productDescription)
			productBarcode = try container.decodeNonEmptyStringIfPresent(forKey: .productBarcode)
			batch = try container.decodeNonEmptyStringIfPresent(forKey: .batch)
			warehouseId = try container.decodeIdIfPresent(forKey: .warehouseId)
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

    public init(copying source: DolibarrInvoiceLine) {
        self.invoiceId = source.invoiceId
        self.label = source.label
        self.refExt = source.refExt
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.unitId = source.unitId
        self.parentLineId = source.parentLineId
        self.infoBits = source.infoBits
        self.vatSourceCode = source.vatSourceCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.discountId = source.discountId
        self.supplierPriceId = source.supplierPriceId
        self.buyPriceExclTax = source.buyPriceExclTax
        self.situationPercent = source.situationPercent
        self.previousLineId = source.previousLineId
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.marginRate = source.marginRate
        self.markRate = source.markRate
        self.multicurrencyUnitPriceExclTax = source.multicurrencyUnitPriceExclTax
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        self.productDescription = source.productDescription
        self.productBarcode = source.productBarcode
        self.batch = source.batch
        self.warehouseId = source.warehouseId
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrInvoiceLine) {
        self.invoiceId = source.invoiceId
        self.label = source.label
        self.refExt = source.refExt
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.unitId = source.unitId
        self.parentLineId = source.parentLineId
        self.infoBits = source.infoBits
        self.vatSourceCode = source.vatSourceCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.discountId = source.discountId
        self.supplierPriceId = source.supplierPriceId
        self.buyPriceExclTax = source.buyPriceExclTax
        self.situationPercent = source.situationPercent
        self.previousLineId = source.previousLineId
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.marginRate = source.marginRate
        self.markRate = source.markRate
        self.multicurrencyUnitPriceExclTax = source.multicurrencyUnitPriceExclTax
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        self.productDescription = source.productDescription
        self.productBarcode = source.productBarcode
        self.batch = source.batch
        self.warehouseId = source.warehouseId
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(invoiceId)
		hasher.combine(optional: label)
		hasher.combine(optional: refExt)
		hasher.combine(optional: productTypeCode)
		hasher.combine(optional: dateStart)
		hasher.combine(optional: dateEnd)
		hasher.combine(optional: unitId)
		hasher.combine(optional: parentLineId)
		hasher.combine(optional: infoBits)
		hasher.combine(optional: vatSourceCode)
		hasher.combine(optional: localTax1Rate)
		hasher.combine(optional: localTax2Rate)
		hasher.combine(optional: discountId)
		hasher.combine(optional: supplierPriceId)
		hasher.combine(optional: buyPriceExclTax)
		hasher.combine(optional: situationPercent)
		hasher.combine(optional: previousLineId)
		hasher.combine(optional: totalLocalTax1)
		hasher.combine(optional: totalLocalTax2)
		hasher.combine(optional: marginRate)
		hasher.combine(optional: markRate)
		hasher.combine(optional: multicurrencyUnitPriceExclTax)
		hasher.combine(optional: multicurrencyTotalExclTax)
		hasher.combine(optional: multicurrencyTotalTax)
		hasher.combine(optional: multicurrencyTotalInclTax)
		hasher.combine(optional: productDescription)
		hasher.combine(optional: productBarcode)
		hasher.combine(optional: batch)
		hasher.combine(optional: warehouseId)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrInvoiceLine else { return false }
		return invoiceId == other.invoiceId
		&& label == other.label
		&& refExt == other.refExt
		&& productTypeCode == other.productTypeCode
		&& dateStart == other.dateStart
		&& dateEnd == other.dateEnd
		&& unitId == other.unitId
		&& parentLineId == other.parentLineId
		&& infoBits == other.infoBits
		&& vatSourceCode == other.vatSourceCode
		&& localTax1Rate == other.localTax1Rate
		&& localTax2Rate == other.localTax2Rate
		&& discountId == other.discountId
		&& supplierPriceId == other.supplierPriceId
		&& buyPriceExclTax == other.buyPriceExclTax
		&& situationPercent == other.situationPercent
		&& previousLineId == other.previousLineId
		&& totalLocalTax1 == other.totalLocalTax1
		&& totalLocalTax2 == other.totalLocalTax2
		&& marginRate == other.marginRate
		&& markRate == other.markRate
		&& multicurrencyUnitPriceExclTax == other.multicurrencyUnitPriceExclTax
		&& multicurrencyTotalExclTax == other.multicurrencyTotalExclTax
		&& multicurrencyTotalTax == other.multicurrencyTotalTax
		&& multicurrencyTotalInclTax == other.multicurrencyTotalInclTax
		&& productDescription == other.productDescription
		&& productBarcode == other.productBarcode
		&& batch == other.batch
		&& warehouseId == other.warehouseId
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(invoiceId, forKey: .invoiceId)
		try container.encodeIfPresentAndNotEmpty(label, forKey: .label)
		try container.encodeIfPresentAndNotEmpty(refExt, forKey: .refExt)
		try container.encodeIfPresentAndNotEmpty(productTypeCode, forKey: .productTypeCode)
		try container.encodeIfPresentAndNotZero(dateStart, forKey: .dateStart)
		try container.encodeIfPresentAndNotZero(dateEnd, forKey: .dateEnd)
		try container.encodeIfPresentAndNotEmpty(unitId, forKey: .unitId)
		try container.encodeIfPresentAndNotEmpty(parentLineId, forKey: .parentLineId)
		try container.encodeIfPresentAndNotEmpty(infoBits, forKey: .infoBits)
		try container.encodeIfPresentAndNotEmpty(vatSourceCode, forKey: .vatSourceCode)
		try container.encodeIfPresentAndNotEmpty(localTax1Rate, forKey: .localTax1Rate)
		try container.encodeIfPresentAndNotEmpty(localTax2Rate, forKey: .localTax2Rate)
		try container.encodeIfPresentAndNotEmpty(discountId, forKey: .discountId)
		try container.encodeIfPresentAndNotEmpty(supplierPriceId, forKey: .supplierPriceId)
		try container.encodeIfPresentAndNotEmpty(buyPriceExclTax, forKey: .buyPriceExclTax)
		try container.encodeIfPresentAndNotEmpty(situationPercent, forKey: .situationPercent)
		try container.encodeIfPresentAndNotEmpty(previousLineId, forKey: .previousLineId)
		try super.encode(to: encoder)
	}

}
