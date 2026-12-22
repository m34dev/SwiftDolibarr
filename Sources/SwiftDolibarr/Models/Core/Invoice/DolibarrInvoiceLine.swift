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
/// pricing, tax, and product details from ``CommonCustomerCommercialTransactionObjectLine``.
///
/// - Note: Requires the **Facture** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrInvoice``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrInvoiceLine: CommonCustomerCommercialTransactionObjectLine {

	// MARK: - Properties

	/// Associated invoice ID
	///
	/// - Mapped Dolibarr property: **fk_facture**
	public var invoiceId: String

	// Optional

	/// External reference of the line, set by another application
	///
	/// - Mapped Dolibarr property: **ref_ext**
	public var refExt: String?

	/// Line progress percentage, for situation invoices
	///
	/// Dolibarr multiplies the line totals by this percentage, and uses `100` when it isn't sent.
	///
	/// - Mapped Dolibarr property: **situation_percent**
	public var situationPercent: String?

	/// ID of the same line in the previous situation invoice, or of the replaced line on a replacement invoice
	///
	/// Saved when adding a line, or when creating an invoice with its lines. Updating a line keeps the saved one.
	///
	/// - Mapped Dolibarr property: **fk_prev_id**
	public var previousLineId: String?

	// Read-only, never encoded

	/// Lot or serial number sold (read-only), on Dolibarr v19+
	///
	/// - Mapped Dolibarr property: **batch**
	public var batch: String?

	/// ID of the warehouse the product was taken from (read-only), on Dolibarr v19+
	///
	/// - Mapped Dolibarr property: **fk_warehouse**
	public var warehouseId: String?

	// Computed

	/// Line progress percentage as a number, `nil` when unset or the value can't be parsed
	public var situationPercentValue: Double? {
		situationPercent.flatMap(Double.init)
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case invoiceId = "fk_facture"
		case refExt = "ref_ext"
		case situationPercent = "situation_percent"
		case previousLineId = "fk_prev_id"
		case batch
		case warehouseId = "fk_warehouse"
	}

	// MARK: - Inits

	public init(
		invoiceId: String = "",
		refExt: String? = nil,
		situationPercent: String? = nil,
		previousLineId: String? = nil,
		batch: String? = nil,
		warehouseId: String? = nil,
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
	) {
		self.invoiceId = invoiceId
		self.refExt = refExt
		self.situationPercent = situationPercent
		self.previousLineId = previousLineId
		self.batch = batch
		self.warehouseId = warehouseId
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
		)
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			invoiceId = try container.decode(String.self, forKey: .invoiceId)
			refExt = try container.decodeNonEmptyStringIfPresent(forKey: .refExt)
			situationPercent = try container.decodeNonEmptyStringIfPresent(forKey: .situationPercent)
			previousLineId = try container.decodeIdIfPresent(forKey: .previousLineId)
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
        self.refExt = source.refExt
        self.situationPercent = source.situationPercent
        self.previousLineId = source.previousLineId
        self.batch = source.batch
        self.warehouseId = source.warehouseId
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrInvoiceLine) {
        self.invoiceId = source.invoiceId
        self.refExt = source.refExt
        self.situationPercent = source.situationPercent
        self.previousLineId = source.previousLineId
        self.batch = source.batch
        self.warehouseId = source.warehouseId
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(invoiceId)
		hasher.combine(optional: refExt)
		hasher.combine(optional: situationPercent)
		hasher.combine(optional: previousLineId)
		hasher.combine(optional: batch)
		hasher.combine(optional: warehouseId)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrInvoiceLine else { return false }
		return invoiceId == other.invoiceId
		&& refExt == other.refExt
		&& situationPercent == other.situationPercent
		&& previousLineId == other.previousLineId
		&& batch == other.batch
		&& warehouseId == other.warehouseId
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(invoiceId, forKey: .invoiceId)
		try container.encodeIfPresent(refExt, forKey: .refExt)
		try container.encodeIfPresent(situationPercent, forKey: .situationPercent)
		try container.encodeIfPresentAndNotEmpty(previousLineId, forKey: .previousLineId)
		try super.encode(to: encoder)
	}

}
