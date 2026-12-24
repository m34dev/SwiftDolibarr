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
//  CommonCommercialTransactionObjectLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/02/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// Base class for Dolibarr commercial transaction line items.
///
/// Extends ``CommonBusinessObjectLine`` with transaction line-specific
/// properties such as pricing, tax rate, discount, product reference,
/// and quantity.
///
/// ## Overview
///
/// Concrete subclasses include ``DolibarrContractLine``, ``DolibarrSupplierInvoiceLine``
/// and ``DolibarrSupplierOrderLine``. Quote, order and customer invoice lines inherit from
/// ``CommonCustomerCommercialTransactionObjectLine``, which adds the fields specific to them.
///
/// ## Updating lines
///
/// On Dolibarr, updating an order, customer invoice or contract line clears the fields missing from the body:
/// send the whole line, as fetched and then edited, rather than only the changed fields.
/// Read-only properties are never encoded, nor are dates set to `0`.
///
/// - SeeAlso: ``CommonCommercialTransactionObject``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public class CommonCommercialTransactionObjectLine: CommonBusinessObjectLine {

	// MARK: - Properties

	// Required

	/// Line special code
	///
	/// - Mapped Dolibarr property: **special_code**
	public var specialCode: String

	/// Line tax rate
	///
	/// - Mapped Dolibarr property: **tva_tx**
	public var taxRate: String

	/// Line unit price excluding tax
	///
	/// - Mapped Dolibarr property: **subprice**
	public var unitPriceExclTax: String

	/// Line discount rate percentage
	///
	/// - Mapped Dolibarr property: **remise_percent**
	public var discountRate: String

	/// Line total amount excluding tax
	///
	/// - Mapped Dolibarr property: **total_ht**
	public var totalExclTax: String

	/// Line total amount including tax
	///
	/// - Mapped Dolibarr property: **total_ttc**
	public var totalInclTax: String

	/// Line total tax amount
	///
	/// - Mapped Dolibarr property: **total_tva**
	public var totalTax: String

	// Optional

	/// Associated product ID
	///
	/// - Mapped Dolibarr property: **fk_product**
	public var productId: String?

	/// Associated product reference
	///
	/// - Mapped Dolibarr property: **product_ref**
	public var productRef: String?

	/// Associated product label
	///
	/// - Mapped Dolibarr property: **product_label**
	public var productLabel: String?

	/// Line quantity
	///
	/// - Mapped Dolibarr property: **qty**
	public var quantity: String?

	/// Line description
	///
	/// - Mapped Dolibarr property: **desc**
	public var description: String?

	/// Line unit price including tax
	///
	/// - Mapped Dolibarr property: **subprice_ttc**
	public var unitPriceInclTax: String?

	/// Line product type code: `0` for a product, `1` for a service, `9` for a title or subtotal line
	///
	/// On supplier invoice lines, Dolibarr uses the product's own type when ``productId`` is set, and this code for a free line.
	///
	/// - Mapped Dolibarr property: **product_type**
	public var productTypeCode: String?

	/// Service start date (Unix timestamp), the planned one on contract lines
	///
	/// - Mapped Dolibarr property: **date_start**
	public var dateStart: Int?

	/// Service end date (Unix timestamp), the planned one on contract lines
	///
	/// - Mapped Dolibarr property: **date_end**
	public var dateEnd: Int?

	/// Line unit ID
	///
	/// - Mapped Dolibarr property: **fk_unit**
	public var unitId: String?

	/// Code of the tax rate, when several rates of the Dolibarr dictionary share the same percentage
	///
	/// Read when creating a quote, order or customer invoice with its lines, and when updating a supplier invoice line
	/// on Dolibarr v25+. The other line routes read it from ``taxRate`` instead, in brackets: `"20 (CODE)"`.
	/// Without it, updating a line clears its tax code.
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

	/// Line unit price excluding tax in the transaction currency
	///
	/// Only sent on ``DolibarrQuoteLine``. For the other lines, Dolibarr converts ``unitPriceExclTax`` with the exchange rate:
	/// sending back a value that no longer matches the unit price would give wrong totals in the transaction currency.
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

	/// Line total amount excluding tax in the transaction currency (read-only)
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ht**
	public var multicurrencyTotalExclTax: String?

	/// Line total tax amount in the transaction currency (read-only)
	///
	/// - Mapped Dolibarr property: **multicurrency_total_tva**
	public var multicurrencyTotalTax: String?

	/// Line total amount including tax in the transaction currency (read-only)
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ttc**
	public var multicurrencyTotalInclTax: String?

	/// Associated product's own description, distinct from the line ``description`` (read-only)
	///
	/// - Mapped Dolibarr property: **product_desc**
	public var productDescription: String?

	/// Associated product barcode (read-only), not returned for contract lines
	///
	/// - Mapped Dolibarr property: **product_barcode**
	public var productBarcode: String?

	// Computed

	/// Line unit price excluding tax as a number, `0` when the value can't be parsed
	public var unitPriceExclTaxValue: Double {
		Double(unitPriceExclTax) ?? 0
	}

	/// Line unit price including tax, derived from the unit price excluding tax and the tax rate
	///
	/// Derived rather than read from **subprice_ttc**, which is missing on some Dolibarr versions
	/// and defaults to `0` on locally created lines.
	public var unitPriceInclTaxValue: Double {
		unitPriceExclTaxValue * (1 + taxRateFraction)
	}

	/// Line quantity as a number, `0` when missing or unparsable
	public var quantityValue: Double {
		Double(quantity ?? "") ?? 0
	}

	/// Line tax rate as a fraction (e.g. `0.2` for 20 %)
	public var taxRateFraction: Double {
		(Double(taxRate) ?? 0) / 100
	}

	/// Line discount rate as a fraction (e.g. `0.1` for 10 %)
	public var discountFraction: Double {
		(Double(discountRate) ?? 0) / 100
	}

	/// Line total amount excluding tax as a number, `0` when the value can't be parsed
	public var totalExclTaxValue: Double {
		Double(totalExclTax) ?? 0
	}

	/// Line total tax amount as a number, `0` when the value can't be parsed
	public var totalTaxValue: Double {
		Double(totalTax) ?? 0
	}

	/// Line total amount including tax as a number, `0` when the value can't be parsed
	public var totalInclTaxValue: Double {
		Double(totalInclTax) ?? 0
	}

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

	/// Line unit price excluding tax in the transaction currency as a number, `nil` when unset or the value can't be parsed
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

	/// Line total amount excluding tax in the transaction currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalExclTaxValue: Double? {
		multicurrencyTotalExclTax.flatMap(Double.init)
	}

	/// Line total tax amount in the transaction currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalTaxValue: Double? {
		multicurrencyTotalTax.flatMap(Double.init)
	}

	/// Line total amount including tax in the transaction currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalInclTaxValue: Double? {
		multicurrencyTotalInclTax.flatMap(Double.init)
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case specialCode = "special_code"
		case taxRate = "tva_tx"
		case unitPriceExclTax = "subprice"
		case unitPriceInclTax = "subprice_ttc"
		case discountRate = "remise_percent"
		case totalExclTax = "total_ht"
		case totalInclTax = "total_ttc"
		case totalTax = "total_tva"
		case productId = "fk_product"
		case productRef = "product_ref"
		case productLabel = "product_label"
		case quantity = "qty"
		case description = "desc"
		case productTypeCode = "product_type"
		case dateStart = "date_start"
		case dateEnd = "date_end"
		case unitId = "fk_unit"
		case taxCode = "vat_src_code"
		case localTax1Rate = "localtax1_tx"
		case localTax2Rate = "localtax2_tx"
		case infoBits = "info_bits"
		case multicurrencyUnitPriceExclTax = "multicurrency_subprice"
		case localTax1Type = "localtax1_type"
		case localTax2Type = "localtax2_type"
		case totalLocalTax1 = "total_localtax1"
		case totalLocalTax2 = "total_localtax2"
		case multicurrencyTotalExclTax = "multicurrency_total_ht"
		case multicurrencyTotalTax = "multicurrency_total_tva"
		case multicurrencyTotalInclTax = "multicurrency_total_ttc"
		case productDescription = "product_desc"
		case productBarcode = "product_barcode"
	}

	// MARK: - Inits

	public init(
		specialCode: String = "0",
		taxRate: String = "0.0",
		unitPriceExclTax: String = "0.0",
		discountRate: String = "0.0",
		totalExclTax: String = "0.0",
		totalInclTax: String = "0.0",
		totalTax: String = "0.0",
		productId: String? = nil,
		productRef: String? = nil,
		productLabel: String? = nil,
		quantity: String? = nil,
		description: String? = nil,
		unitPriceInclTax: String? = nil,
		productTypeCode: String? = nil,
		dateStart: Int? = nil,
		dateEnd: Int? = nil,
		unitId: String? = nil,
		taxCode: String? = nil,
		localTax1Rate: String? = nil,
		localTax2Rate: String? = nil,
		infoBits: String? = nil,
		multicurrencyUnitPriceExclTax: String? = nil,
		localTax1Type: String? = nil,
		localTax2Type: String? = nil,
		totalLocalTax1: String? = nil,
		totalLocalTax2: String? = nil,
		multicurrencyTotalExclTax: String? = nil,
		multicurrencyTotalTax: String? = nil,
		multicurrencyTotalInclTax: String? = nil,
		productDescription: String? = nil,
		productBarcode: String? = nil,
		id: String = "",
		rang: String = ""
	) {
		self.specialCode = specialCode
		self.taxRate = taxRate
		self.unitPriceExclTax = unitPriceExclTax
		self.discountRate = discountRate
		self.totalExclTax = totalExclTax
		self.totalInclTax = totalInclTax
		self.totalTax = totalTax
		self.productId = productId
		self.productRef = productRef
		self.productLabel = productLabel
		self.quantity = quantity
		self.description = description
		self.unitPriceInclTax = unitPriceInclTax
		self.productTypeCode = productTypeCode
		self.dateStart = dateStart
		self.dateEnd = dateEnd
		self.unitId = unitId
		self.taxCode = taxCode
		self.localTax1Rate = localTax1Rate
		self.localTax2Rate = localTax2Rate
		self.infoBits = infoBits
		self.multicurrencyUnitPriceExclTax = multicurrencyUnitPriceExclTax
		self.localTax1Type = localTax1Type
		self.localTax2Type = localTax2Type
		self.totalLocalTax1 = totalLocalTax1
		self.totalLocalTax2 = totalLocalTax2
		self.multicurrencyTotalExclTax = multicurrencyTotalExclTax
		self.multicurrencyTotalTax = multicurrencyTotalTax
		self.multicurrencyTotalInclTax = multicurrencyTotalInclTax
		self.productDescription = productDescription
		self.productBarcode = productBarcode
		super.init(id: id, rang: rang)
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			specialCode = try container.decodeIfPresent(MultiType.self, forKey: .specialCode)?.stringValue ?? "0"
			taxRate = try container.decode(MultiType.self, forKey: .taxRate).stringValue
			unitPriceExclTax = try container.decode(MultiType.self, forKey: .unitPriceExclTax).stringValue
			discountRate = try container.decode(MultiType.self, forKey: .discountRate).stringValue
			totalExclTax = try container.decode(MultiType.self, forKey: .totalExclTax).stringValue
			totalInclTax = try container.decode(MultiType.self, forKey: .totalInclTax).stringValue
			totalTax = try container.decode(MultiType.self, forKey: .totalTax).stringValue
			productId = try container.decodeIfPresent(MultiType.self, forKey: .productId)?.stringValue
			productRef = try container.decodeIfPresent(String.self, forKey: .productRef)
			productLabel = try container.decodeIfPresent(String.self, forKey: .productLabel)
			quantity = try container.decodeIfPresent(MultiType.self, forKey: .quantity)?.stringValue
			description = try container.decodeIfPresent(String.self, forKey: .description)
			unitPriceInclTax = try container.decodeIfPresent(MultiType.self, forKey: .unitPriceInclTax)?.stringValue
			productTypeCode = try container.decodeNonEmptyStringIfPresent(forKey: .productTypeCode)
			dateStart = try container.decodeTimestampIfPresent(forKey: .dateStart)
			dateEnd = try container.decodeTimestampIfPresent(forKey: .dateEnd)
			unitId = try container.decodeIdIfPresent(forKey: .unitId)
			taxCode = try container.decodeNonEmptyStringIfPresent(forKey: .taxCode)
			localTax1Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax1Rate)
			localTax2Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax2Rate)
			infoBits = try container.decodeNonEmptyStringIfPresent(forKey: .infoBits)
			multicurrencyUnitPriceExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyUnitPriceExclTax)
			localTax1Type = try container.decodeNonEmptyStringIfPresent(forKey: .localTax1Type)
			localTax2Type = try container.decodeNonEmptyStringIfPresent(forKey: .localTax2Type)
			totalLocalTax1 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax1)
			totalLocalTax2 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax2)
			multicurrencyTotalExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalExclTax)
			multicurrencyTotalTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalTax)
			multicurrencyTotalInclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalInclTax)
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

    public init(copying source: CommonCommercialTransactionObjectLine) {
        self.specialCode = source.specialCode
        self.taxRate = source.taxRate
        self.unitPriceExclTax = source.unitPriceExclTax
        self.discountRate = source.discountRate
        self.totalExclTax = source.totalExclTax
        self.totalInclTax = source.totalInclTax
        self.totalTax = source.totalTax
        self.productId = source.productId
        self.productRef = source.productRef
        self.productLabel = source.productLabel
        self.quantity = source.quantity
        self.description = source.description
        self.unitPriceInclTax = source.unitPriceInclTax
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.unitId = source.unitId
        self.taxCode = source.taxCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.infoBits = source.infoBits
        self.multicurrencyUnitPriceExclTax = source.multicurrencyUnitPriceExclTax
        self.localTax1Type = source.localTax1Type
        self.localTax2Type = source.localTax2Type
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        self.productDescription = source.productDescription
        self.productBarcode = source.productBarcode
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: CommonCommercialTransactionObjectLine) {
        self.specialCode = source.specialCode
        self.taxRate = source.taxRate
        self.unitPriceExclTax = source.unitPriceExclTax
        self.discountRate = source.discountRate
        self.totalExclTax = source.totalExclTax
        self.totalInclTax = source.totalInclTax
        self.totalTax = source.totalTax
        self.productId = source.productId
        self.productRef = source.productRef
        self.productLabel = source.productLabel
        self.quantity = source.quantity
        self.description = source.description
        self.unitPriceInclTax = source.unitPriceInclTax
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.unitId = source.unitId
        self.taxCode = source.taxCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.infoBits = source.infoBits
        self.multicurrencyUnitPriceExclTax = source.multicurrencyUnitPriceExclTax
        self.localTax1Type = source.localTax1Type
        self.localTax2Type = source.localTax2Type
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        self.productDescription = source.productDescription
        self.productBarcode = source.productBarcode
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(specialCode)
		hasher.combine(taxRate)
		hasher.combine(unitPriceExclTax)
		hasher.combine(discountRate)
		hasher.combine(totalExclTax)
		hasher.combine(totalInclTax)
		hasher.combine(totalTax)
		hasher.combine(optional: productId)
		hasher.combine(optional: productRef)
		hasher.combine(optional: productLabel)
		hasher.combine(optional: quantity)
		hasher.combine(optional: description)
		hasher.combine(optional: unitPriceInclTax)
		hasher.combine(optional: productTypeCode)
		hasher.combine(optional: dateStart)
		hasher.combine(optional: dateEnd)
		hasher.combine(optional: unitId)
		hasher.combine(optional: taxCode)
		hasher.combine(optional: localTax1Rate)
		hasher.combine(optional: localTax2Rate)
		hasher.combine(optional: infoBits)
		hasher.combine(optional: multicurrencyUnitPriceExclTax)
		hasher.combine(optional: localTax1Type)
		hasher.combine(optional: localTax2Type)
		hasher.combine(optional: totalLocalTax1)
		hasher.combine(optional: totalLocalTax2)
		hasher.combine(optional: multicurrencyTotalExclTax)
		hasher.combine(optional: multicurrencyTotalTax)
		hasher.combine(optional: multicurrencyTotalInclTax)
		hasher.combine(optional: productDescription)
		hasher.combine(optional: productBarcode)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? CommonCommercialTransactionObjectLine else { return false }
		return specialCode == other.specialCode
		&& taxRate == other.taxRate
		&& unitPriceExclTax == other.unitPriceExclTax
		&& discountRate == other.discountRate
		&& totalExclTax == other.totalExclTax
		&& totalInclTax == other.totalInclTax
		&& totalTax == other.totalTax
		&& productId == other.productId
		&& productRef == other.productRef
		&& productLabel == other.productLabel
		&& quantity == other.quantity
		&& description == other.description
		&& unitPriceInclTax == other.unitPriceInclTax
		&& hasSameDetails(as: other)
		&& super.isEqual(to: other)
	}

	/// Compares the optional details, apart from ``isEqual(to:)`` to keep its expression quick to type-check
	private func hasSameDetails(as other: CommonCommercialTransactionObjectLine) -> Bool {
		productTypeCode == other.productTypeCode
		&& dateStart == other.dateStart
		&& dateEnd == other.dateEnd
		&& unitId == other.unitId
		&& taxCode == other.taxCode
		&& localTax1Rate == other.localTax1Rate
		&& localTax2Rate == other.localTax2Rate
		&& infoBits == other.infoBits
		&& multicurrencyUnitPriceExclTax == other.multicurrencyUnitPriceExclTax
		&& localTax1Type == other.localTax1Type
		&& localTax2Type == other.localTax2Type
		&& totalLocalTax1 == other.totalLocalTax1
		&& totalLocalTax2 == other.totalLocalTax2
		&& multicurrencyTotalExclTax == other.multicurrencyTotalExclTax
		&& multicurrencyTotalTax == other.multicurrencyTotalTax
		&& multicurrencyTotalInclTax == other.multicurrencyTotalInclTax
		&& productDescription == other.productDescription
		&& productBarcode == other.productBarcode
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(specialCode, forKey: .specialCode)
		try container.encode(taxRate, forKey: .taxRate)
		try container.encode(unitPriceExclTax, forKey: .unitPriceExclTax)
		try container.encode(discountRate, forKey: .discountRate)
		try container.encode(totalExclTax, forKey: .totalExclTax)
		try container.encode(totalInclTax, forKey: .totalInclTax)
		try container.encode(totalTax, forKey: .totalTax)
		try container.encodeIfPresent(productId, forKey: .productId)
		try container.encodeIfPresent(productRef, forKey: .productRef)
		try container.encodeIfPresent(productLabel, forKey: .productLabel)
		try container.encodeIfPresent(quantity, forKey: .quantity)
		try container.encodeIfPresent(description, forKey: .description)
		try container.encodeIfPresent(unitPriceInclTax, forKey: .unitPriceInclTax)
		try container.encodeIfPresent(productTypeCode, forKey: .productTypeCode)
		try container.encodeIfPresentAndNotZero(dateStart, forKey: .dateStart)
		try container.encodeIfPresentAndNotZero(dateEnd, forKey: .dateEnd)
		try container.encodeIfPresent(unitId, forKey: .unitId)
		try container.encodeIfPresent(taxCode, forKey: .taxCode)
		try container.encodeIfPresent(localTax1Rate, forKey: .localTax1Rate)
		try container.encodeIfPresent(localTax2Rate, forKey: .localTax2Rate)
		try container.encodeIfPresent(infoBits, forKey: .infoBits)
		try super.encode(to: encoder)
	}

}
