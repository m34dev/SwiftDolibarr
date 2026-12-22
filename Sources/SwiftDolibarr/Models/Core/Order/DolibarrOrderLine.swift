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
//  DolibarrOrderLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 18/01/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single line item within a Dolibarr order.
///
/// Each line references its parent order via ``orderId`` and inherits
/// pricing, tax, and product details from ``CommonCommercialTransactionObjectLine``.
///
/// ## Encoding
///
/// The same body adds a line with `POST /orders/{id}/lines` and updates one with `PUT /orders/{id}/lines/{lineid}`.
/// Dolibarr's update replaces the whole line: it clears the label, external reference, dates, unit, parent line,
/// local tax rates, option bits and supplier price missing from the body, and resets the product type to `0`.
/// So send the whole line, as fetched and then edited, rather than only the changed fields.
///
/// The fields noted as read-only are never encoded: Dolibarr computes them or reads them from the product.
///
/// Dates are Unix timestamps: `0`, `""` and `null` decode as `nil`.
///
/// - Note: Requires the **commande** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrOrder``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrOrderLine: CommonCommercialTransactionObjectLine {

	// MARK: - Properties

	// Required

	/// Associated order ID
	///
	/// - Mapped Dolibarr property: **fk_commande**
	public var orderId: String

	// Optional

	/// Line custom label
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String?

	/// Line external reference, set by an external system
	///
	/// - Mapped Dolibarr property: **ref_ext**
	public var refExt: String?

	/// Reference the customer gives to this line, on Dolibarr develop
	///
	/// Only saved when adding the line: `PUT /orders/{id}/lines/{lineid}` keeps the saved one.
	///
	/// - Mapped Dolibarr property: **ref_customer**
	public var customerRef: String?

	/// Line product type code: `0` for a product, `1` for a service, `9` for a title or subtotal line
	///
	/// When adding a line, Dolibarr uses the product's own type if ``productId`` is set, and this code for a free line.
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

	/// Line unit ID
	///
	/// - Mapped Dolibarr property: **fk_unit**
	public var unitId: String?

	/// Parent line ID, for a line nested under another one
	///
	/// - Mapped Dolibarr property: **fk_parent_line**
	public var parentLineId: String?

	/// Code of the line tax rate, when the tax dictionary has several rates with the same percentage
	///
	/// Only read when creating an order with its lines. The line routes read the code from the tax rate,
	/// e.g. `20 (CODE)` in ``CommonCommercialTransactionObjectLine/taxRate``, and clear it otherwise.
	///
	/// - Mapped Dolibarr property: **vat_src_code**
	public var vatSourceCode: String?

	/// Line local tax 1 rate
	///
	/// - Mapped Dolibarr property: **localtax1_tx**
	public var localTax1Rate: String?

	/// Line local tax 2 rate
	///
	/// - Mapped Dolibarr property: **localtax2_tx**
	public var localTax2Rate: String?

	/// Line option bits: bit 0 for a French non-collected VAT (NPR), bit 1 for a discount line
	///
	/// - Mapped Dolibarr property: **info_bits**
	public var infoBits: String?

	/// Supplier price ID the buy price comes from
	///
	/// - Mapped Dolibarr property: **fk_fournprice**
	public var supplierPriceId: String?

	/// Line unit buy price excluding tax, used to compute the margin
	///
	/// Dolibarr uses its default buy price when it is not sent.
	///
	/// - Mapped Dolibarr property: **pa_ht**
	public var buyPriceExclTax: String?

	/// Line margin rate percentage, relative to the buy price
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

	/// Associated product description
	///
	/// - Mapped Dolibarr property: **product_desc**
	///
	/// - Note: Read-only, never encoded.
	public var productDescription: String?

	/// Associated product barcode
	///
	/// - Mapped Dolibarr property: **product_barcode**
	///
	/// - Note: Read-only, never encoded.
	public var productBarcode: String?

	/// Product managed in lots or serial numbers: `0` no, `1` lots, `2` serial numbers
	///
	/// - Mapped Dolibarr property: **product_tobatch**
	///
	/// - Note: Read-only, never encoded.
	public var productToBatch: String?

	/// Product unit weight
	///
	/// - Mapped Dolibarr property: **weight**
	///
	/// - Note: Read-only, never encoded.
	public var weight: String?

	/// Product weight unit, a power of ten of kilograms, e.g. `0` for kg, `-3` for g
	///
	/// - Mapped Dolibarr property: **weight_units**
	///
	/// - Note: Read-only, never encoded.
	public var weightUnits: String?

	/// Product unit volume
	///
	/// - Mapped Dolibarr property: **volume**
	///
	/// - Note: Read-only, never encoded.
	public var volume: String?

	/// Product volume unit, a power of ten of cubic metres, e.g. `0` for m³, `-3` for dm³
	///
	/// - Mapped Dolibarr property: **volume_units**
	///
	/// - Note: Read-only, never encoded.
	public var volumeUnits: String?

	/// Product packaging quantity, on Dolibarr v22+
	///
	/// - Mapped Dolibarr property: **packaging**
	///
	/// - Note: Read-only, never encoded.
	public var packaging: String?

	/// Line unit price excluding tax, in the order currency
	///
	/// - Mapped Dolibarr property: **multicurrency_subprice**
	///
	/// - Note: Read-only, never encoded: Dolibarr computes it from the unit price and the exchange rate,
	///   but would keep an outdated one sent along with a new unit price.
	public var multicurrencyUnitPriceExclTax: String?

	/// Line total amount excluding tax, in the order currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ht**
	///
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalExclTax: String?

	/// Line total tax amount, in the order currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_tva**
	///
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalTax: String?

	/// Line total amount including tax, in the order currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ttc**
	///
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalInclTax: String?

	// Computed

	/// Associated product type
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

	/// Line unit buy price excluding tax as a number, `nil` when unset or the value can't be parsed
	public var buyPriceExclTaxValue: Double? {
		buyPriceExclTax.flatMap(Double.init)
	}

	/// Line total of local tax 1 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax1Value: Double? {
		totalLocalTax1.flatMap(Double.init)
	}

	/// Line total of local tax 2 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax2Value: Double? {
		totalLocalTax2.flatMap(Double.init)
	}

	/// Line unit price excluding tax, in the order currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyUnitPriceExclTaxValue: Double? {
		multicurrencyUnitPriceExclTax.flatMap(Double.init)
	}

	/// Line total amount excluding tax, in the order currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalExclTaxValue: Double? {
		multicurrencyTotalExclTax.flatMap(Double.init)
	}

	/// Line total tax amount, in the order currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalTaxValue: Double? {
		multicurrencyTotalTax.flatMap(Double.init)
	}

	/// Line total amount including tax, in the order currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalInclTaxValue: Double? {
		multicurrencyTotalInclTax.flatMap(Double.init)
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case orderId = "fk_commande"
		case label
		case refExt = "ref_ext"
		case customerRef = "ref_customer"
		case productTypeCode = "product_type"
		case dateStart = "date_start"
		case dateEnd = "date_end"
		case unitId = "fk_unit"
		case parentLineId = "fk_parent_line"
		case vatSourceCode = "vat_src_code"
		case localTax1Rate = "localtax1_tx"
		case localTax2Rate = "localtax2_tx"
		case infoBits = "info_bits"
		case supplierPriceId = "fk_fournprice"
		case buyPriceExclTax = "pa_ht"
		case marginRate = "marge_tx"
		case markRate = "marque_tx"
		case totalLocalTax1 = "total_localtax1"
		case totalLocalTax2 = "total_localtax2"
		case productDescription = "product_desc"
		case productBarcode = "product_barcode"
		case productToBatch = "product_tobatch"
		case weight
		case weightUnits = "weight_units"
		case volume
		case volumeUnits = "volume_units"
		case packaging
		case multicurrencyUnitPriceExclTax = "multicurrency_subprice"
		case multicurrencyTotalExclTax = "multicurrency_total_ht"
		case multicurrencyTotalTax = "multicurrency_total_tva"
		case multicurrencyTotalInclTax = "multicurrency_total_ttc"
	}

	// MARK: - Inits

	public init(
		orderId: String = "",
		label: String? = nil,
		refExt: String? = nil,
		customerRef: String? = nil,
		productTypeCode: String? = nil,
		dateStart: Int? = nil,
		dateEnd: Int? = nil,
		unitId: String? = nil,
		parentLineId: String? = nil,
		vatSourceCode: String? = nil,
		localTax1Rate: String? = nil,
		localTax2Rate: String? = nil,
		infoBits: String? = nil,
		supplierPriceId: String? = nil,
		buyPriceExclTax: String? = nil,
		marginRate: String? = nil,
		markRate: String? = nil,
		totalLocalTax1: String? = nil,
		totalLocalTax2: String? = nil,
		productDescription: String? = nil,
		productBarcode: String? = nil,
		productToBatch: String? = nil,
		weight: String? = nil,
		weightUnits: String? = nil,
		volume: String? = nil,
		volumeUnits: String? = nil,
		packaging: String? = nil,
		multicurrencyUnitPriceExclTax: String? = nil,
		multicurrencyTotalExclTax: String? = nil,
		multicurrencyTotalTax: String? = nil,
		multicurrencyTotalInclTax: String? = nil,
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
		self.orderId = orderId
		self.label = label
		self.refExt = refExt
		self.customerRef = customerRef
		self.productTypeCode = productTypeCode
		self.dateStart = dateStart
		self.dateEnd = dateEnd
		self.unitId = unitId
		self.parentLineId = parentLineId
		self.vatSourceCode = vatSourceCode
		self.localTax1Rate = localTax1Rate
		self.localTax2Rate = localTax2Rate
		self.infoBits = infoBits
		self.supplierPriceId = supplierPriceId
		self.buyPriceExclTax = buyPriceExclTax
		self.marginRate = marginRate
		self.markRate = markRate
		self.totalLocalTax1 = totalLocalTax1
		self.totalLocalTax2 = totalLocalTax2
		self.productDescription = productDescription
		self.productBarcode = productBarcode
		self.productToBatch = productToBatch
		self.weight = weight
		self.weightUnits = weightUnits
		self.volume = volume
		self.volumeUnits = volumeUnits
		self.packaging = packaging
		self.multicurrencyUnitPriceExclTax = multicurrencyUnitPriceExclTax
		self.multicurrencyTotalExclTax = multicurrencyTotalExclTax
		self.multicurrencyTotalTax = multicurrencyTotalTax
		self.multicurrencyTotalInclTax = multicurrencyTotalInclTax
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
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			orderId = try container.decode(String.self, forKey: .orderId)
			label = try container.decodeNonEmptyStringIfPresent(forKey: .label)
			refExt = try container.decodeNonEmptyStringIfPresent(forKey: .refExt)
			customerRef = try container.decodeNonEmptyStringIfPresent(forKey: .customerRef)
			productTypeCode = try container.decodeNonEmptyStringIfPresent(forKey: .productTypeCode)
			dateStart = try container.decodeTimestampIfPresent(forKey: .dateStart)
			dateEnd = try container.decodeTimestampIfPresent(forKey: .dateEnd)
			unitId = try container.decodeIdIfPresent(forKey: .unitId)
			parentLineId = try container.decodeIdIfPresent(forKey: .parentLineId)
			vatSourceCode = try container.decodeNonEmptyStringIfPresent(forKey: .vatSourceCode)
			localTax1Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax1Rate)
			localTax2Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax2Rate)
			infoBits = try container.decodeNonEmptyStringIfPresent(forKey: .infoBits)
			supplierPriceId = try container.decodeIdIfPresent(forKey: .supplierPriceId)
			buyPriceExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .buyPriceExclTax)
			marginRate = try container.decodeNonEmptyStringIfPresent(forKey: .marginRate)
			markRate = try container.decodeNonEmptyStringIfPresent(forKey: .markRate)
			totalLocalTax1 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax1)
			totalLocalTax2 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax2)
			productDescription = try container.decodeNonEmptyStringIfPresent(forKey: .productDescription)
			productBarcode = try container.decodeNonEmptyStringIfPresent(forKey: .productBarcode)
			productToBatch = try container.decodeNonEmptyStringIfPresent(forKey: .productToBatch)
			weight = try container.decodeNonEmptyStringIfPresent(forKey: .weight)
			weightUnits = try container.decodeNonEmptyStringIfPresent(forKey: .weightUnits)
			volume = try container.decodeNonEmptyStringIfPresent(forKey: .volume)
			volumeUnits = try container.decodeNonEmptyStringIfPresent(forKey: .volumeUnits)
			packaging = try container.decodeNonEmptyStringIfPresent(forKey: .packaging)
			multicurrencyUnitPriceExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyUnitPriceExclTax)
			multicurrencyTotalExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalExclTax)
			multicurrencyTotalTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalTax)
			multicurrencyTotalInclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalInclTax)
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

    public init(copying source: DolibarrOrderLine) {
        self.orderId = source.orderId
        self.label = source.label
        self.refExt = source.refExt
        self.customerRef = source.customerRef
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.unitId = source.unitId
        self.parentLineId = source.parentLineId
        self.vatSourceCode = source.vatSourceCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.infoBits = source.infoBits
        self.supplierPriceId = source.supplierPriceId
        self.buyPriceExclTax = source.buyPriceExclTax
        self.marginRate = source.marginRate
        self.markRate = source.markRate
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.productDescription = source.productDescription
        self.productBarcode = source.productBarcode
        self.productToBatch = source.productToBatch
        self.weight = source.weight
        self.weightUnits = source.weightUnits
        self.volume = source.volume
        self.volumeUnits = source.volumeUnits
        self.packaging = source.packaging
        self.multicurrencyUnitPriceExclTax = source.multicurrencyUnitPriceExclTax
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrOrderLine) {
        self.orderId = source.orderId
        self.label = source.label
        self.refExt = source.refExt
        self.customerRef = source.customerRef
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.unitId = source.unitId
        self.parentLineId = source.parentLineId
        self.vatSourceCode = source.vatSourceCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.infoBits = source.infoBits
        self.supplierPriceId = source.supplierPriceId
        self.buyPriceExclTax = source.buyPriceExclTax
        self.marginRate = source.marginRate
        self.markRate = source.markRate
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.productDescription = source.productDescription
        self.productBarcode = source.productBarcode
        self.productToBatch = source.productToBatch
        self.weight = source.weight
        self.weightUnits = source.weightUnits
        self.volume = source.volume
        self.volumeUnits = source.volumeUnits
        self.packaging = source.packaging
        self.multicurrencyUnitPriceExclTax = source.multicurrencyUnitPriceExclTax
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(orderId)
		hasher.combine(optional: label)
		hasher.combine(optional: refExt)
		hasher.combine(optional: customerRef)
		hasher.combine(optional: productTypeCode)
		hasher.combine(optional: dateStart)
		hasher.combine(optional: dateEnd)
		hasher.combine(optional: unitId)
		hasher.combine(optional: parentLineId)
		hasher.combine(optional: vatSourceCode)
		hasher.combine(optional: localTax1Rate)
		hasher.combine(optional: localTax2Rate)
		hasher.combine(optional: infoBits)
		hasher.combine(optional: supplierPriceId)
		hasher.combine(optional: buyPriceExclTax)
		hasher.combine(optional: marginRate)
		hasher.combine(optional: markRate)
		hasher.combine(optional: totalLocalTax1)
		hasher.combine(optional: totalLocalTax2)
		hasher.combine(optional: productDescription)
		hasher.combine(optional: productBarcode)
		hasher.combine(optional: productToBatch)
		hasher.combine(optional: weight)
		hasher.combine(optional: weightUnits)
		hasher.combine(optional: volume)
		hasher.combine(optional: volumeUnits)
		hasher.combine(optional: packaging)
		hasher.combine(optional: multicurrencyUnitPriceExclTax)
		hasher.combine(optional: multicurrencyTotalExclTax)
		hasher.combine(optional: multicurrencyTotalTax)
		hasher.combine(optional: multicurrencyTotalInclTax)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrOrderLine else { return false }
		return orderId == other.orderId
		&& label == other.label
		&& refExt == other.refExt
		&& customerRef == other.customerRef
		&& productTypeCode == other.productTypeCode
		&& dateStart == other.dateStart
		&& dateEnd == other.dateEnd
		&& unitId == other.unitId
		&& parentLineId == other.parentLineId
		&& vatSourceCode == other.vatSourceCode
		&& localTax1Rate == other.localTax1Rate
		&& localTax2Rate == other.localTax2Rate
		&& infoBits == other.infoBits
		&& supplierPriceId == other.supplierPriceId
		&& buyPriceExclTax == other.buyPriceExclTax
		&& marginRate == other.marginRate
		&& markRate == other.markRate
		&& totalLocalTax1 == other.totalLocalTax1
		&& totalLocalTax2 == other.totalLocalTax2
		&& productDescription == other.productDescription
		&& productBarcode == other.productBarcode
		&& productToBatch == other.productToBatch
		&& weight == other.weight
		&& weightUnits == other.weightUnits
		&& volume == other.volume
		&& volumeUnits == other.volumeUnits
		&& packaging == other.packaging
		&& multicurrencyUnitPriceExclTax == other.multicurrencyUnitPriceExclTax
		&& multicurrencyTotalExclTax == other.multicurrencyTotalExclTax
		&& multicurrencyTotalTax == other.multicurrencyTotalTax
		&& multicurrencyTotalInclTax == other.multicurrencyTotalInclTax
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(orderId, forKey: .orderId)
		try container.encodeIfPresentAndNotEmpty(label, forKey: .label)
		try container.encodeIfPresentAndNotEmpty(refExt, forKey: .refExt)
		try container.encodeIfPresentAndNotEmpty(customerRef, forKey: .customerRef)
		try container.encodeIfPresentAndNotEmpty(productTypeCode, forKey: .productTypeCode)
		try container.encodeIfPresentAndNotZero(dateStart, forKey: .dateStart)
		try container.encodeIfPresentAndNotZero(dateEnd, forKey: .dateEnd)
		try container.encodeIfPresentAndNotEmpty(unitId, forKey: .unitId)
		try container.encodeIfPresentAndNotEmpty(parentLineId, forKey: .parentLineId)
		try container.encodeIfPresentAndNotEmpty(vatSourceCode, forKey: .vatSourceCode)
		try container.encodeIfPresentAndNotEmpty(localTax1Rate, forKey: .localTax1Rate)
		try container.encodeIfPresentAndNotEmpty(localTax2Rate, forKey: .localTax2Rate)
		try container.encodeIfPresentAndNotEmpty(infoBits, forKey: .infoBits)
		try container.encodeIfPresentAndNotEmpty(supplierPriceId, forKey: .supplierPriceId)
		try container.encodeIfPresentAndNotEmpty(buyPriceExclTax, forKey: .buyPriceExclTax)
		try super.encode(to: encoder)
	}

}
