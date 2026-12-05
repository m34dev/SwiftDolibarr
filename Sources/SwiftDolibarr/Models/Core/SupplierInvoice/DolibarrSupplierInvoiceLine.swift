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

	/// Line product type code: `0` for a product, `1` for a service
	///
	/// Dolibarr uses the product's own type when ``productId`` is set, and this code for a free line.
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

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case supplierInvoiceId = "fk_facture_fourn"
		case supplierProductRef = "ref_supplier"
		case productTypeCode = "product_type"
		case dateStart = "date_start"
		case dateEnd = "date_end"
	}

	/// Keys read by the line routes, `POST /supplierinvoices/{id}/lines` and `PUT /supplierinvoices/{id}/lines/{lineid}`.
	///
	/// Encoded only, alongside `desc` and `subprice` that `POST /supplierinvoices` reads for the invoice's lines.
	enum LineRouteCodingKeys: String, CodingKey {
		case lineDescription = "description"
		case unitPriceExclTax = "pu_ht"
	}

	// MARK: - Inits

	public init(
		supplierInvoiceId: String = "",
		supplierProductRef: String? = nil,
		productTypeCode: String? = nil,
		dateStart: Int? = nil,
		dateEnd: Int? = nil,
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
		self.supplierInvoiceId = supplierInvoiceId
		self.supplierProductRef = supplierProductRef
		self.productTypeCode = productTypeCode
		self.dateStart = dateStart
		self.dateEnd = dateEnd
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
			supplierInvoiceId = try container.decode(String.self, forKey: .supplierInvoiceId)
			supplierProductRef = try container.decodeIfPresent(String.self, forKey: .supplierProductRef)
			productTypeCode = try container.decodeIfPresent(MultiType.self, forKey: .productTypeCode)?.stringValue
			dateStart = try Self.timestamp(from: container.decodeIfPresent(MultiType.self, forKey: .dateStart))
			dateEnd = try Self.timestamp(from: container.decodeIfPresent(MultiType.self, forKey: .dateEnd))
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
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrSupplierInvoiceLine) {
        self.supplierInvoiceId = source.supplierInvoiceId
        self.supplierProductRef = source.supplierProductRef
        self.productTypeCode = source.productTypeCode
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(supplierInvoiceId)
		hasher.combine(optional: supplierProductRef)
		hasher.combine(optional: productTypeCode)
		hasher.combine(optional: dateStart)
		hasher.combine(optional: dateEnd)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrSupplierInvoiceLine else { return false }
		return supplierInvoiceId == other.supplierInvoiceId
		&& supplierProductRef == other.supplierProductRef
		&& productTypeCode == other.productTypeCode
		&& dateStart == other.dateStart
		&& dateEnd == other.dateEnd
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(supplierInvoiceId, forKey: .supplierInvoiceId)
		try container.encodeIfPresent(supplierProductRef, forKey: .supplierProductRef)
		try container.encodeIfPresent(productTypeCode, forKey: .productTypeCode)
		try container.encodeIfPresentAndNotZero(dateStart, forKey: .dateStart)
		try container.encodeIfPresentAndNotZero(dateEnd, forKey: .dateEnd)
		var lineRouteContainer = encoder.container(keyedBy: LineRouteCodingKeys.self)
		try lineRouteContainer.encodeIfPresent(description, forKey: .lineDescription)
		try lineRouteContainer.encode(unitPriceExclTax, forKey: .unitPriceExclTax)
		try super.encode(to: encoder)
	}

	// MARK: - Helpers

	/// Converts a timestamp returned as a number, a numeric string, an empty string or `null`, treating `0` as missing.
	private static func timestamp(from value: MultiType?) -> Int? {
		guard let timestamp = value?.intValue, timestamp > 0 else { return nil }
		return timestamp
	}

}
