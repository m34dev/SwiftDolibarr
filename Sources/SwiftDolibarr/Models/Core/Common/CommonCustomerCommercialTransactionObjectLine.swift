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
//  CommonCustomerCommercialTransactionObjectLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 22/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// Base class for the line items of customer commercial transactions: quotes, orders and invoices.
///
/// Extends ``CommonCommercialTransactionObjectLine`` with the custom label, parent line,
/// fixed discount, buying price and margins.
///
/// Contract lines only have the buying price and supplier price, mapped on ``DolibarrContractLine``.
/// The API returns some of these fields for supplier lines, but doesn't save them.
///
/// ## Overview
///
/// Concrete subclasses are ``DolibarrQuoteLine``, ``DolibarrOrderLine`` and ``DolibarrInvoiceLine``.
///
/// - SeeAlso: ``CommonCommercialTransactionObject``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public class CommonCustomerCommercialTransactionObjectLine: CommonCommercialTransactionObjectLine {

	// MARK: - Properties

	// Optional

	/// Custom line label, distinct from the product's own ``productLabel``
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String?

	/// Parent line ID, for a line nested under another one
	///
	/// Saved by the line routes only: when creating an object with its lines, Dolibarr nests the lines following a line of type `9` under it.
	///
	/// - Mapped Dolibarr property: **fk_parent_line**
	public var parentLineId: String?

	/// Fixed discount ID, when the line uses a discount granted to the third party
	///
	/// Saved when adding a line, or when creating an order or invoice with its lines. Updating a line ignores it.
	///
	/// - Mapped Dolibarr property: **fk_remise_except**
	public var discountId: String?

	/// Unit buying price excluding tax, used to compute the margin
	///
	/// When it isn't sent for a new line, Dolibarr sets it from the settings of the Margin module.
	///
	/// - Mapped Dolibarr property: **pa_ht**
	public var buyPriceExclTax: String?

	/// Supplier price ID the buying price comes from
	///
	/// - Mapped Dolibarr property: **fk_fournprice**
	/// - SeeAlso: ``DolibarrProductSupplierPrice``
	public var supplierPriceId: String?

	// Read-only, never encoded

	/// Margin as a percentage of the buying price, unset without a buying price (read-only)
	///
	/// - Mapped Dolibarr property: **marge_tx**
	public var marginRate: String?

	/// Margin as a percentage of the discounted unit price, unset when that price is zero (read-only)
	///
	/// - Mapped Dolibarr property: **marque_tx**
	public var markRate: String?

	// Computed

	/// Unit buying price excluding tax as a number, `nil` when unset or the value can't be parsed
	public var buyPriceExclTaxValue: Double? {
		buyPriceExclTax.flatMap(Double.init)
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
		case label
		case parentLineId = "fk_parent_line"
		case discountId = "fk_remise_except"
		case buyPriceExclTax = "pa_ht"
		case supplierPriceId = "fk_fournprice"
		case marginRate = "marge_tx"
		case markRate = "marque_tx"
	}

	// MARK: - Inits

	public init(
		label: String? = nil,
		parentLineId: String? = nil,
		discountId: String? = nil,
		buyPriceExclTax: String? = nil,
		supplierPriceId: String? = nil,
		marginRate: String? = nil,
		markRate: String? = nil,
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
		self.label = label
		self.parentLineId = parentLineId
		self.discountId = discountId
		self.buyPriceExclTax = buyPriceExclTax
		self.supplierPriceId = supplierPriceId
		self.marginRate = marginRate
		self.markRate = markRate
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
			productTypeCode: productTypeCode,
			dateStart: dateStart,
			dateEnd: dateEnd,
			unitId: unitId,
			taxCode: taxCode,
			localTax1Rate: localTax1Rate,
			localTax2Rate: localTax2Rate,
			infoBits: infoBits,
			multicurrencyUnitPriceExclTax: multicurrencyUnitPriceExclTax,
			localTax1Type: localTax1Type,
			localTax2Type: localTax2Type,
			totalLocalTax1: totalLocalTax1,
			totalLocalTax2: totalLocalTax2,
			multicurrencyTotalExclTax: multicurrencyTotalExclTax,
			multicurrencyTotalTax: multicurrencyTotalTax,
			multicurrencyTotalInclTax: multicurrencyTotalInclTax,
			productDescription: productDescription,
			productBarcode: productBarcode,
			id: id,
			rang: rang
		)
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			label = try container.decodeNonEmptyStringIfPresent(forKey: .label)
			parentLineId = try container.decodeIdIfPresent(forKey: .parentLineId)
			discountId = try container.decodeIdIfPresent(forKey: .discountId)
			buyPriceExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .buyPriceExclTax)
			supplierPriceId = try container.decodeIdIfPresent(forKey: .supplierPriceId)
			marginRate = try container.decodeNonEmptyStringIfPresent(forKey: .marginRate)
			markRate = try container.decodeNonEmptyStringIfPresent(forKey: .markRate)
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

    public init(copying source: CommonCustomerCommercialTransactionObjectLine) {
        self.label = source.label
        self.parentLineId = source.parentLineId
        self.discountId = source.discountId
        self.buyPriceExclTax = source.buyPriceExclTax
        self.supplierPriceId = source.supplierPriceId
        self.marginRate = source.marginRate
        self.markRate = source.markRate
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: CommonCustomerCommercialTransactionObjectLine) {
        self.label = source.label
        self.parentLineId = source.parentLineId
        self.discountId = source.discountId
        self.buyPriceExclTax = source.buyPriceExclTax
        self.supplierPriceId = source.supplierPriceId
        self.marginRate = source.marginRate
        self.markRate = source.markRate
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(optional: label)
		hasher.combine(optional: parentLineId)
		hasher.combine(optional: discountId)
		hasher.combine(optional: buyPriceExclTax)
		hasher.combine(optional: supplierPriceId)
		hasher.combine(optional: marginRate)
		hasher.combine(optional: markRate)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? CommonCustomerCommercialTransactionObjectLine else { return false }
		return label == other.label
		&& parentLineId == other.parentLineId
		&& discountId == other.discountId
		&& buyPriceExclTax == other.buyPriceExclTax
		&& supplierPriceId == other.supplierPriceId
		&& marginRate == other.marginRate
		&& markRate == other.markRate
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfPresent(label, forKey: .label)
		try container.encodeIfPresent(parentLineId, forKey: .parentLineId)
		try container.encodeIfPresent(discountId, forKey: .discountId)
		try container.encodeIfPresent(buyPriceExclTax, forKey: .buyPriceExclTax)
		try container.encodeIfPresent(supplierPriceId, forKey: .supplierPriceId)
		try super.encode(to: encoder)
	}

}
