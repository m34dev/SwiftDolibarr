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
//  DolibarrSupplierInvoiceLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 15/09/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single line item within a Dolibarr supplier invoice.
///
/// Each line references its parent supplier invoice via ``supplierInvoiceId`` and inherits
/// pricing, tax, and product details from ``CommonCommercialTransactionObjectLine``.
///
/// ## Writing lines
///
/// The same encoded body works for the three routes that write supplier invoice lines:
/// - `POST /supplierinvoices` with the lines in the invoice's `lines`, which reads `desc` and `subprice`
/// - `POST /supplierinvoices/{id}/lines` and `PUT /supplierinvoices/{id}/lines/{lineid}`, which read
///   `description` and `pu_ht` instead, so the description and the unit price excluding tax are sent under both keys
///
/// Up to Dolibarr v24, `PUT /supplierinvoices/{id}/lines/{lineid}` clears every field missing from the body, so
/// send the whole line, as fetched and then edited, rather than only the changed fields.
/// A missing product ID is cleared on every version, unlinking the line from its product.
///
/// `DELETE /supplierinvoices/{id}/lines/{lineid}` has no body. Lines can only be added, updated or deleted
/// while the supplier invoice is a draft.
///
/// - Note: Requires the **Supplier invoice (Facture fournisseur)** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrSupplierInvoice``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrSupplierInvoiceLine: CommonCommercialTransactionObjectLine {

	// MARK: - Properties

	/// Associated supplier invoice ID
	///
	/// - Mapped Dolibarr property: **fk_facture_fourn**
	public var supplierInvoiceId: String

	/// Supplier's own reference for the product on this line
	///
	/// - Mapped Dolibarr property: **ref_supplier**
	public var supplierProductRef: String?

	// Read-only, never encoded

	/// Fixed discount ID, when the line uses a credit note, a deposit or a discount granted by the supplier (read-only)
	///
	/// - Mapped Dolibarr property: **fk_remise_except**
	public var discountId: String?

	/// Parent line ID, for a line nested under another one (read-only)
	///
	/// - Mapped Dolibarr property: **fk_parent_line**
	public var parentLineId: String?

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case supplierInvoiceId = "fk_facture_fourn"
		case supplierProductRef = "ref_supplier"
		case discountId = "fk_remise_except"
		case parentLineId = "fk_parent_line"
		// Encoded only: the line routes, `POST /supplierinvoices/{id}/lines` and `PUT /supplierinvoices/{id}/lines/{lineid}`,
		// read these instead of `desc` and `subprice`, which `POST /supplierinvoices` reads for the invoice's lines
		case lineRouteDescription = "description"
		case lineRouteUnitPriceExclTax = "pu_ht"
	}

	// MARK: - Inits

	public init(
		supplierInvoiceId: String = "",
		supplierProductRef: String? = nil,
		discountId: String? = nil,
		parentLineId: String? = nil,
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
		self.supplierInvoiceId = supplierInvoiceId
		self.supplierProductRef = supplierProductRef
		self.discountId = discountId
		self.parentLineId = parentLineId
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
			rang: rang,
		)
		self.arrayOptions = arrayOptions
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			supplierInvoiceId = try container.decode(String.self, forKey: .supplierInvoiceId)
			supplierProductRef = try container.decodeIfPresent(String.self, forKey: .supplierProductRef)
			discountId = try container.decodeIdIfPresent(forKey: .discountId)
			parentLineId = try container.decodeIdIfPresent(forKey: .parentLineId)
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

    public init(copying source: DolibarrSupplierInvoiceLine) {
        self.supplierInvoiceId = source.supplierInvoiceId
        self.supplierProductRef = source.supplierProductRef
        self.discountId = source.discountId
        self.parentLineId = source.parentLineId
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrSupplierInvoiceLine) {
        self.supplierInvoiceId = source.supplierInvoiceId
        self.supplierProductRef = source.supplierProductRef
        self.discountId = source.discountId
        self.parentLineId = source.parentLineId
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(supplierInvoiceId)
		hasher.combine(optional: supplierProductRef)
		hasher.combine(optional: discountId)
		hasher.combine(optional: parentLineId)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrSupplierInvoiceLine else { return false }
		return supplierInvoiceId == other.supplierInvoiceId
		&& supplierProductRef == other.supplierProductRef
		&& discountId == other.discountId
		&& parentLineId == other.parentLineId
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(supplierInvoiceId, forKey: .supplierInvoiceId)
		try container.encodeIfPresent(supplierProductRef, forKey: .supplierProductRef)
		try container.encodeIfPresent(description, forKey: .lineRouteDescription)
		try container.encode(unitPriceExclTax, forKey: .lineRouteUnitPriceExclTax)
		try super.encode(to: encoder)
	}

}
