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
/// pricing, tax, and product details from ``CommonCustomerCommercialTransactionObjectLine``.
///
/// ## Writing lines
///
/// The same encoded body works for `POST /proposals`, with the lines in the quote's `lines`,
/// `POST /proposals/{id}/line` and `PUT /proposals/{id}/lines/{lineid}`. Read-only properties are never encoded.
///
/// Unlike for order, invoice and contract lines, updating a quote line keeps the fields missing from the body, so a property set to `nil`
/// isn't cleared. To clear a label, date, unit or other optional field, set it to an empty string, or to `0` for a date.
///
/// ``multicurrencyUnitPriceExclTax`` is sent on quote lines only. Dolibarr doesn't compute it again when
/// ``unitPriceExclTax`` changes: update both, or set it to `"0"` to have Dolibarr convert the unit price with the
/// quote's exchange rate. Even in the main currency, do so to change a unit price to zero: Dolibarr computes a zero
/// unit price from this one. It's ignored when creating a quote with its lines.
///
/// Lines can only be added or updated while the quote is a draft.
///
/// - Note: Requires the **Propal** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrQuote``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrQuoteLine: CommonCustomerCommercialTransactionObjectLine {

	// MARK: - Properties

	/// Associated quote ID
	///
	/// - Mapped Dolibarr property: **fk_propal**
	public var quoteId: String

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case quoteId = "fk_propal"
		// Encoded only: decoded by the superclass
		case dateStart = "date_start"
		case dateEnd = "date_end"
		case multicurrencyUnitPriceExclTax = "multicurrency_subprice"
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
		buyPriceExclTax: String? = nil,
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
		arrayOptions: [String: MultiType]? = nil
	) {
		self.quoteId = quoteId
		super.init(
			label: label,
			parentLineId: parentLineId,
			discountId: discountId,
			buyPriceExclTax: buyPriceExclTax,
			supplierPriceId: supplierPriceId,
			marginRate: marginRate,
			markRate: markRate,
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
			rang: rang,
			arrayOptions: arrayOptions
		)
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			quoteId = try container.decode(MultiType.self, forKey: .quoteId).stringValue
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
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrQuoteLine) {
		self.quoteId = source.quoteId
		super.copy(source)
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(quoteId)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrQuoteLine else { return false }
		return quoteId == other.quoteId
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(quoteId, forKey: .quoteId)
		try container.encodeIfPresent(multicurrencyUnitPriceExclTax, forKey: .multicurrencyUnitPriceExclTax)
		// The superclass leaves zero dates out, but that's how `PUT /proposals/{id}/lines/{lineid}` clears a date
		if dateStart == 0 {
			try container.encode(0, forKey: .dateStart)
		}
		if dateEnd == 0 {
			try container.encode(0, forKey: .dateEnd)
		}
		try super.encode(to: encoder)
	}

}
