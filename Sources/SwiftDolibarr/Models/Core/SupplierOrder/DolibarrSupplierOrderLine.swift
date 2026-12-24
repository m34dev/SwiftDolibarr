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
//  DolibarrSupplierOrderLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 15/09/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single line item within a Dolibarr supplier order.
///
/// Each line references its parent supplier order via ``supplierOrderId`` and inherits
/// pricing, tax, and product details from ``CommonCommercialTransactionObjectLine``.
///
/// ## Writing lines
///
/// The encoded body works for `POST /supplierorders` with the lines in the order's `lines`, and for
/// `POST /supplierorders/{id}/lines` (Dolibarr v23+). `PUT /supplierorders/{id}/lines/{lineid}` (v25+) refuses it:
/// that route only accepts the fields it can change, and answers with an error for any other, such as the order ID or totals.
///
/// - Note: Requires the **Supplier order (Commande fournisseur)** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrSupplierOrder``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrSupplierOrderLine: CommonCommercialTransactionObjectLine {

	// MARK: - Properties

	/// Associated supplier order ID
	///
	/// - Mapped Dolibarr property: **fk_commande**
	public var supplierOrderId: String

	/// Supplier's own reference for the product on this line
	///
	/// - Mapped Dolibarr property: **ref_fourn**
	public var supplierProductRef: String?

	/// Supplier price ID to use when adding the line
	///
	/// Dolibarr only returns it when the **PRODUCT_USE_SUPPLIER_PACKAGING** option is on: the ID of the supplier price
	/// the ``packaging`` comes from. `POST /supplierorders/{id}/lines` (v23+) uses it to check the supplier price and packaging,
	/// depending on the Dolibarr settings, and doesn't save it on the line.
	///
	/// - Mapped Dolibarr property: **fk_fournprice**, encoded as **fk_prod_fourn_price**, the key Dolibarr reads
	/// - SeeAlso: ``DolibarrProductSupplierPrice``
	public var supplierPriceId: String?

	// Read-only, never encoded

	/// Parent line ID, for a line nested under another one (read-only)
	///
	/// - Mapped Dolibarr property: **fk_parent_line**
	public var parentLineId: String?

	/// Product managed in lots or serial numbers (read-only): `0` no, `1` lots, `2` serial numbers
	///
	/// - Mapped Dolibarr property: **product_tobatch**
	public var productToBatch: String?

	/// Whether the product is managed in stock (read-only), `1` when it is, on Dolibarr v24+
	///
	/// - Mapped Dolibarr property: **stockable_product**
	public var stockableProduct: String?

	/// Supplier packaging quantity of the product (read-only), with the **PRODUCT_USE_SUPPLIER_PACKAGING** option
	///
	/// - Mapped Dolibarr property: **packaging**
	public var packaging: String?

	// Computed

	/// Supplier packaging quantity as a number, `nil` when unset or the value can't be parsed
	public var packagingValue: Double? {
		packaging.flatMap(Double.init)
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case supplierOrderId = "fk_commande"
		case supplierProductRef = "ref_fourn"
		case supplierPriceId = "fk_fournprice"
		// Encoded only: `POST /supplierorders/{id}/lines` reads this instead of `fk_fournprice`
		case lineRouteSupplierPriceId = "fk_prod_fourn_price"
		case parentLineId = "fk_parent_line"
		case productToBatch = "product_tobatch"
		case stockableProduct = "stockable_product"
		case packaging
	}

	// MARK: - Inits

	public init(
		supplierOrderId: String = "",
		supplierProductRef: String? = nil,
		supplierPriceId: String? = nil,
		parentLineId: String? = nil,
		productToBatch: String? = nil,
		stockableProduct: String? = nil,
		packaging: String? = nil,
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
	) {
		self.supplierOrderId = supplierOrderId
		self.supplierProductRef = supplierProductRef
		self.supplierPriceId = supplierPriceId
		self.parentLineId = parentLineId
		self.productToBatch = productToBatch
		self.stockableProduct = stockableProduct
		self.packaging = packaging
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
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			supplierOrderId = try container.decode(String.self, forKey: .supplierOrderId)
			supplierProductRef = try container.decodeIfPresent(String.self, forKey: .supplierProductRef)
			supplierPriceId = try container.decodeIdIfPresent(forKey: .supplierPriceId)
			parentLineId = try container.decodeIdIfPresent(forKey: .parentLineId)
			productToBatch = try container.decodeNonEmptyStringIfPresent(forKey: .productToBatch)
			stockableProduct = try container.decodeNonEmptyStringIfPresent(forKey: .stockableProduct)
			packaging = try container.decodeNonEmptyStringIfPresent(forKey: .packaging)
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

    public init(copying source: DolibarrSupplierOrderLine) {
        self.supplierOrderId = source.supplierOrderId
        self.supplierProductRef = source.supplierProductRef
        self.supplierPriceId = source.supplierPriceId
        self.parentLineId = source.parentLineId
        self.productToBatch = source.productToBatch
        self.stockableProduct = source.stockableProduct
        self.packaging = source.packaging
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrSupplierOrderLine) {
        self.supplierOrderId = source.supplierOrderId
        self.supplierProductRef = source.supplierProductRef
        self.supplierPriceId = source.supplierPriceId
        self.parentLineId = source.parentLineId
        self.productToBatch = source.productToBatch
        self.stockableProduct = source.stockableProduct
        self.packaging = source.packaging
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(supplierOrderId)
		hasher.combine(optional: supplierProductRef)
		hasher.combine(optional: supplierPriceId)
		hasher.combine(optional: parentLineId)
		hasher.combine(optional: productToBatch)
		hasher.combine(optional: stockableProduct)
		hasher.combine(optional: packaging)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrSupplierOrderLine else { return false }
		return supplierOrderId == other.supplierOrderId
		&& supplierProductRef == other.supplierProductRef
		&& supplierPriceId == other.supplierPriceId
		&& parentLineId == other.parentLineId
		&& productToBatch == other.productToBatch
		&& stockableProduct == other.stockableProduct
		&& packaging == other.packaging
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(supplierOrderId, forKey: .supplierOrderId)
		try container.encodeIfPresent(supplierProductRef, forKey: .supplierProductRef)
		try container.encodeIfPresentAndNotEmpty(supplierPriceId, forKey: .lineRouteSupplierPriceId)
		try super.encode(to: encoder)
	}

}
