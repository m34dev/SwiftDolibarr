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
//  DolibarrQuoteLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 13/08/2025.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single line item within a Dolibarr quote.
///
/// Each line references its parent quote via ``quoteId`` and inherits
/// pricing, tax, and product details from ``CommonCommercialTransactionObjectLine``.
///
/// ## Writing lines
///
/// The same encoded body works for `POST /proposals`, with the lines in the quote's `lines`,
/// `POST /proposals/{id}/line` and `PUT /proposals/{id}/lines/{lineid}`. Read-only properties are never encoded.
///
/// Updating a line keeps the fields missing from the body, so a property set to `nil` isn't cleared.
/// To clear a label, date, unit or other optional field, set it to an empty string, or to `0` for a date.
///
/// Lines can only be added or updated while the quote is a draft.
///
/// - Note: Requires the **Propal** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrQuote``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrQuoteLine: CommonCommercialTransactionObjectLine {

	// MARK: - Properties

	// Required

	/// Associated quote ID
	///
	/// - Mapped Dolibarr property: **fk_propal**
	public var quoteId: String

	// Optional

	/// Custom line label, distinct from the product's own ``productLabel``
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String?

	/// Line product type code: `0` for a product, `1` for a service, `9` for a title or subtotal line
	///
	/// - Mapped Dolibarr property: **product_type**
	public var productTypeCode: String?

	/// Service start date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_start**
	public var dateStart: Int?

	/// Service end date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_end**
	public var dateEnd: Int?

	/// Parent line ID, for a line nested under another one
	///
	/// Saved by the line routes only: when creating a quote, Dolibarr nests the lines following a line of type `9` under it.
	///
	/// - Mapped Dolibarr property: **fk_parent_line**
	public var parentLineId: String?

	/// Line unit ID
	///
	/// - Mapped Dolibarr property: **fk_unit**
	public var unitId: String?

	/// Code of the tax rate, when several rates of the Dolibarr dictionary share the same percentage
	///
	/// Read when creating a quote with its lines. The line routes ignore it and read the code from ``taxRate`` instead,
	/// in brackets: `"20 (CODE)"`. Without it, updating a line clears its tax code.
	///
	/// - Mapped Dolibarr property: **vat_src_code**
	public var taxCode: String?

	/// Line local tax 1 rate percentage
	///
	/// - Mapped Dolibarr property: **localtax1_tx**
	public var localTax1Rate: String?

	/// Line local tax 2 rate percentage
	///
	/// - Mapped Dolibarr property: **localtax2_tx**
	public var localTax2Rate: String?

	/// Line tax flags, bit `1` set when the tax is NPR (non perçue récupérable: shown but not collected)
	///
	/// - Mapped Dolibarr property: **info_bits**
	public var infoBits: String?

	/// Fixed discount ID, when the line uses a discount granted to the third party
	///
	/// Only saved when adding a line to an existing quote.
	///
	/// - Mapped Dolibarr property: **fk_remise_except**
	public var discountId: String?

	/// Unit buying price excluding tax, used to compute the margin
	///
	/// When it isn't sent for a new line, Dolibarr sets it from the settings of the Margin module.
	///
	/// - Mapped Dolibarr property: **pa_ht**
	public var buyPrice: String?

	/// Supplier price ID the buying price comes from
	///
	/// - Mapped Dolibarr property: **fk_fournprice**
	/// - SeeAlso: ``DolibarrProductSupplierPrice``
	public var supplierPriceId: String?

	/// Line unit price excluding tax in the quote currency
	///
	/// Dolibarr doesn't compute it again when ``unitPriceExclTax`` changes: update both, or set it to `"0"` to have
	/// Dolibarr convert the unit price with the quote's exchange rate. Ignored when creating a quote with its lines.
	///
	/// - Mapped Dolibarr property: **multicurrency_subprice**
	public var multicurrencyUnitPriceExclTax: String?

	// Read-only, never encoded

	/// Line local tax 1 type (read-only)
	///
	/// - Mapped Dolibarr property: **localtax1_type**
	public var localTax1Type: String?

	/// Line local tax 2 type (read-only)
	///
	/// - Mapped Dolibarr property: **localtax2_type**
	public var localTax2Type: String?

	/// Line total of local tax 1 (read-only)
	///
	/// - Mapped Dolibarr property: **total_localtax1**
	public var totalLocalTax1: String?

	/// Line total of local tax 2 (read-only)
	///
	/// - Mapped Dolibarr property: **total_localtax2**
	public var totalLocalTax2: String?

	/// Line total amount excluding tax in the quote currency (read-only)
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ht**
	public var multicurrencyTotalExclTax: String?

	/// Line total tax amount in the quote currency (read-only)
	///
	/// - Mapped Dolibarr property: **multicurrency_total_tva**
	public var multicurrencyTotalTax: String?

	/// Line total amount including tax in the quote currency (read-only)
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ttc**
	public var multicurrencyTotalInclTax: String?

	/// Margin as a percentage of the buying price, unset without a buying price (read-only)
	///
	/// - Mapped Dolibarr property: **marge_tx**
	public var marginRate: String?

	/// Margin as a percentage of the discounted unit price, unset when that price is zero (read-only)
	///
	/// - Mapped Dolibarr property: **marque_tx**
	public var markRate: String?

	/// Associated product's own description, distinct from the line ``description`` (read-only)
	///
	/// - Mapped Dolibarr property: **product_desc**
	public var productDescription: String?

	/// Associated product barcode (read-only)
	///
	/// - Mapped Dolibarr property: **product_barcode**
	public var productBarcode: String?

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

	/// Whether the line tax is NPR (non perçue récupérable), shown but not collected
	public var isTaxNPR: Bool {
		guard let flags = infoBits.flatMap(Int.init) else { return false }
		return flags & 1 == 1
	}

	/// Line local tax 1 rate percentage as a number, `nil` when unset or the value can't be parsed
	public var localTax1RateValue: Double? {
		localTax1Rate.flatMap(Double.init)
	}

	/// Line local tax 2 rate percentage as a number, `nil` when unset or the value can't be parsed
	public var localTax2RateValue: Double? {
		localTax2Rate.flatMap(Double.init)
	}

	/// Unit buying price excluding tax as a number, `nil` when unset or the value can't be parsed
	public var buyPriceValue: Double? {
		buyPrice.flatMap(Double.init)
	}

	/// Line unit price excluding tax in the quote currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyUnitPriceExclTaxValue: Double? {
		multicurrencyUnitPriceExclTax.flatMap(Double.init)
	}

	/// Line total of local tax 1 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax1Value: Double? {
		totalLocalTax1.flatMap(Double.init)
	}

	/// Line total of local tax 2 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax2Value: Double? {
		totalLocalTax2.flatMap(Double.init)
	}

	/// Line total amount excluding tax in the quote currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalExclTaxValue: Double? {
		multicurrencyTotalExclTax.flatMap(Double.init)
	}

	/// Line total tax amount in the quote currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalTaxValue: Double? {
		multicurrencyTotalTax.flatMap(Double.init)
	}

	/// Line total amount including tax in the quote currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalInclTaxValue: Double? {
		multicurrencyTotalInclTax.flatMap(Double.init)
	}

	/// Margin rate percentage as a number, `nil` when unset or the value can't be parsed
	public var marginRateValue: Double? {
		marginRate.flatMap(Double.init)
	}

	/// Mark rate percentage as a number, `nil` when unset or the value can't be parsed
	public var markRateValue: Double? {
		markRate.flatMap(Double.init)
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case quoteId = "fk_propal"
		case label
		case productTypeCode = "product_type"
		case dateStart = "date_start"
		case dateEnd = "date_end"
		case parentLineId = "fk_parent_line"
		case unitId = "fk_unit"
		case taxCode = "vat_src_code"
		case localTax1Rate = "localtax1_tx"
		case localTax2Rate = "localtax2_tx"
		case infoBits = "info_bits"
		case discountId = "fk_remise_except"
		case buyPrice = "pa_ht"
		case supplierPriceId = "fk_fournprice"
		case multicurrencyUnitPriceExclTax = "multicurrency_subprice"
		case localTax1Type = "localtax1_type"
		case localTax2Type = "localtax2_type"
		case totalLocalTax1 = "total_localtax1"
		case totalLocalTax2 = "total_localtax2"
		case multicurrencyTotalExclTax = "multicurrency_total_ht"
		case multicurrencyTotalTax = "multicurrency_total_tva"
		case multicurrencyTotalInclTax = "multicurrency_total_ttc"
		case marginRate = "marge_tx"
		case markRate = "marque_tx"
		case productDescription = "product_desc"
		case productBarcode = "product_barcode"
	}

	// MARK: - Inits

	public init(
		quoteId: String = "",
		label: String? = nil,
		productTypeCode: String? = nil,
		dateStart: Int? = nil,
		dateEnd: Int? = nil,
		parentLineId: String? = nil,
		unitId: String? = nil,
		taxCode: String? = nil,
		localTax1Rate: String? = nil,
		localTax2Rate: String? = nil,
		infoBits: String? = nil,
		discountId: String? = nil,
		buyPrice: String? = nil,
		supplierPriceId: String? = nil,
		multicurrencyUnitPriceExclTax: String? = nil,
		localTax1Type: String? = nil,
		localTax2Type: String? = nil,
		totalLocalTax1: String? = nil,
		totalLocalTax2: String? = nil,
		multicurrencyTotalExclTax: String? = nil,
		multicurrencyTotalTax: String? = nil,
		multicurrencyTotalInclTax: String? = nil,
		marginRate: String? = nil,
		markRate: String? = nil,
		productDescription: String? = nil,
		productBarcode: String? = nil,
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
		self.quoteId = quoteId
		self.label = label
		self.productTypeCode = productTypeCode
		self.dateStart = dateStart
		self.dateEnd = dateEnd
		self.parentLineId = parentLineId
		self.unitId = unitId
		self.taxCode = taxCode
		self.localTax1Rate = localTax1Rate
		self.localTax2Rate = localTax2Rate
		self.infoBits = infoBits
		self.discountId = discountId
		self.buyPrice = buyPrice
		self.supplierPriceId = supplierPriceId
		self.multicurrencyUnitPriceExclTax = multicurrencyUnitPriceExclTax
		self.localTax1Type = localTax1Type
		self.localTax2Type = localTax2Type
		self.totalLocalTax1 = totalLocalTax1
		self.totalLocalTax2 = totalLocalTax2
		self.multicurrencyTotalExclTax = multicurrencyTotalExclTax
		self.multicurrencyTotalTax = multicurrencyTotalTax
		self.multicurrencyTotalInclTax = multicurrencyTotalInclTax
		self.marginRate = marginRate
		self.markRate = markRate
		self.productDescription = productDescription
		self.productBarcode = productBarcode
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
			quoteId = try container.decode(MultiType.self, forKey: .quoteId).stringValue
			label = try container.decodeNonEmptyStringIfPresent(forKey: .label)
			productTypeCode = try container.decodeNonEmptyStringIfPresent(forKey: .productTypeCode)
			dateStart = try container.decodeTimestampIfPresent(forKey: .dateStart)
			dateEnd = try container.decodeTimestampIfPresent(forKey: .dateEnd)
			parentLineId = try container.decodeIdIfPresent(forKey: .parentLineId)
			unitId = try container.decodeIdIfPresent(forKey: .unitId)
			taxCode = try container.decodeNonEmptyStringIfPresent(forKey: .taxCode)
			localTax1Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax1Rate)
			localTax2Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax2Rate)
			infoBits = try container.decodeNonEmptyStringIfPresent(forKey: .infoBits)
			discountId = try container.decodeIdIfPresent(forKey: .discountId)
			buyPrice = try container.decodeNonEmptyStringIfPresent(forKey: .buyPrice)
			supplierPriceId = try container.decodeIdIfPresent(forKey: .supplierPriceId)
			multicurrencyUnitPriceExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyUnitPriceExclTax)
			localTax1Type = try container.decodeNonEmptyStringIfPresent(forKey: .localTax1Type)
			localTax2Type = try container.decodeNonEmptyStringIfPresent(forKey: .localTax2Type)
			totalLocalTax1 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax1)
			totalLocalTax2 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax2)
			multicurrencyTotalExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalExclTax)
			multicurrencyTotalTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalTax)
			multicurrencyTotalInclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalInclTax)
			marginRate = try container.decodeNonEmptyStringIfPresent(forKey: .marginRate)
			markRate = try container.decodeNonEmptyStringIfPresent(forKey: .markRate)
			productDescription = try container.decodeNonEmptyStringIfPresent(forKey: .productDescription)
			productBarcode = try container.decodeNonEmptyStringIfPresent(forKey: .productBarcode)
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

    public init(copying source: DolibarrQuoteLine) {
        self.quoteId = source.quoteId
        self.label = source.label
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.parentLineId = source.parentLineId
        self.unitId = source.unitId
        self.taxCode = source.taxCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.infoBits = source.infoBits
        self.discountId = source.discountId
        self.buyPrice = source.buyPrice
        self.supplierPriceId = source.supplierPriceId
        self.multicurrencyUnitPriceExclTax = source.multicurrencyUnitPriceExclTax
        self.localTax1Type = source.localTax1Type
        self.localTax2Type = source.localTax2Type
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        self.marginRate = source.marginRate
        self.markRate = source.markRate
        self.productDescription = source.productDescription
        self.productBarcode = source.productBarcode
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrQuoteLine) {
        self.quoteId = source.quoteId
        self.label = source.label
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.parentLineId = source.parentLineId
        self.unitId = source.unitId
        self.taxCode = source.taxCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.infoBits = source.infoBits
        self.discountId = source.discountId
        self.buyPrice = source.buyPrice
        self.supplierPriceId = source.supplierPriceId
        self.multicurrencyUnitPriceExclTax = source.multicurrencyUnitPriceExclTax
        self.localTax1Type = source.localTax1Type
        self.localTax2Type = source.localTax2Type
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        self.marginRate = source.marginRate
        self.markRate = source.markRate
        self.productDescription = source.productDescription
        self.productBarcode = source.productBarcode
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(quoteId)
		hasher.combine(optional: label)
		hasher.combine(optional: productTypeCode)
		hasher.combine(optional: dateStart)
		hasher.combine(optional: dateEnd)
		hasher.combine(optional: parentLineId)
		hasher.combine(optional: unitId)
		hasher.combine(optional: taxCode)
		hasher.combine(optional: localTax1Rate)
		hasher.combine(optional: localTax2Rate)
		hasher.combine(optional: infoBits)
		hasher.combine(optional: discountId)
		hasher.combine(optional: buyPrice)
		hasher.combine(optional: supplierPriceId)
		hasher.combine(optional: multicurrencyUnitPriceExclTax)
		hasher.combine(optional: localTax1Type)
		hasher.combine(optional: localTax2Type)
		hasher.combine(optional: totalLocalTax1)
		hasher.combine(optional: totalLocalTax2)
		hasher.combine(optional: multicurrencyTotalExclTax)
		hasher.combine(optional: multicurrencyTotalTax)
		hasher.combine(optional: multicurrencyTotalInclTax)
		hasher.combine(optional: marginRate)
		hasher.combine(optional: markRate)
		hasher.combine(optional: productDescription)
		hasher.combine(optional: productBarcode)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrQuoteLine else { return false }
		return quoteId == other.quoteId
		&& label == other.label
		&& productTypeCode == other.productTypeCode
		&& dateStart == other.dateStart
		&& dateEnd == other.dateEnd
		&& parentLineId == other.parentLineId
		&& unitId == other.unitId
		&& taxCode == other.taxCode
		&& localTax1Rate == other.localTax1Rate
		&& localTax2Rate == other.localTax2Rate
		&& infoBits == other.infoBits
		&& discountId == other.discountId
		&& buyPrice == other.buyPrice
		&& supplierPriceId == other.supplierPriceId
		&& multicurrencyUnitPriceExclTax == other.multicurrencyUnitPriceExclTax
		&& localTax1Type == other.localTax1Type
		&& localTax2Type == other.localTax2Type
		&& totalLocalTax1 == other.totalLocalTax1
		&& totalLocalTax2 == other.totalLocalTax2
		&& multicurrencyTotalExclTax == other.multicurrencyTotalExclTax
		&& multicurrencyTotalTax == other.multicurrencyTotalTax
		&& multicurrencyTotalInclTax == other.multicurrencyTotalInclTax
		&& marginRate == other.marginRate
		&& markRate == other.markRate
		&& productDescription == other.productDescription
		&& productBarcode == other.productBarcode
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(quoteId, forKey: .quoteId)
		// Empty strings and zero dates are sent: that's how `PUT /proposals/{id}/lines/{lineid}` clears a field
		try container.encodeIfPresent(label, forKey: .label)
		try container.encodeIfPresent(productTypeCode, forKey: .productTypeCode)
		try container.encodeIfPresent(dateStart, forKey: .dateStart)
		try container.encodeIfPresent(dateEnd, forKey: .dateEnd)
		try container.encodeIfPresent(parentLineId, forKey: .parentLineId)
		try container.encodeIfPresent(unitId, forKey: .unitId)
		try container.encodeIfPresent(taxCode, forKey: .taxCode)
		try container.encodeIfPresent(localTax1Rate, forKey: .localTax1Rate)
		try container.encodeIfPresent(localTax2Rate, forKey: .localTax2Rate)
		try container.encodeIfPresent(infoBits, forKey: .infoBits)
		try container.encodeIfPresent(discountId, forKey: .discountId)
		try container.encodeIfPresent(buyPrice, forKey: .buyPrice)
		try container.encodeIfPresent(supplierPriceId, forKey: .supplierPriceId)
		try container.encodeIfPresent(multicurrencyUnitPriceExclTax, forKey: .multicurrencyUnitPriceExclTax)
		try super.encode(to: encoder)
	}

}
