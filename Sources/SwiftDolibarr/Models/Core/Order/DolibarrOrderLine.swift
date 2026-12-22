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
/// pricing, tax, and product details from ``CommonCustomerCommercialTransactionObjectLine``.
///
/// - Note: Requires the **commande** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrOrder``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrOrderLine: CommonCustomerCommercialTransactionObjectLine {

	// MARK: - Properties

	/// Associated order ID
	///
	/// - Mapped Dolibarr property: **fk_commande**
	public var orderId: String

	// Optional

	/// External reference of the line, set by another application
	///
	/// - Mapped Dolibarr property: **ref_ext**
	public var refExt: String?

	/// Reference the customer gives to the line, on Dolibarr develop
	///
	/// Saved when adding a line, or when creating an order with its lines. Updating a line keeps the saved one.
	///
	/// - Mapped Dolibarr property: **ref_customer**
	public var customerRef: String?

	// Read-only, never encoded

	/// Product managed in lots or serial numbers (read-only): `0` no, `1` lots, `2` serial numbers
	///
	/// - Mapped Dolibarr property: **product_tobatch**
	public var productToBatch: String?

	/// Product unit weight (read-only)
	///
	/// - Mapped Dolibarr property: **weight**
	public var weight: String?

	/// Product weight unit (read-only), a power of ten of kilograms, e.g. `0` for kg, `-3` for g
	///
	/// - Mapped Dolibarr property: **weight_units**
	public var weightUnits: String?

	/// Product unit volume (read-only)
	///
	/// - Mapped Dolibarr property: **volume**
	public var volume: String?

	/// Product volume unit (read-only), a power of ten of cubic metres, e.g. `0` for m³, `-3` for dm³
	///
	/// - Mapped Dolibarr property: **volume_units**
	public var volumeUnits: String?

	/// Product packaging quantity (read-only), on Dolibarr v22+
	///
	/// - Mapped Dolibarr property: **packaging**
	public var packaging: String?

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case orderId = "fk_commande"
		case refExt = "ref_ext"
		case customerRef = "ref_customer"
		case productToBatch = "product_tobatch"
		case weight
		case weightUnits = "weight_units"
		case volume
		case volumeUnits = "volume_units"
		case packaging
	}

	// MARK: - Inits

	public init(
		orderId: String = "",
		refExt: String? = nil,
		customerRef: String? = nil,
		productToBatch: String? = nil,
		weight: String? = nil,
		weightUnits: String? = nil,
		volume: String? = nil,
		volumeUnits: String? = nil,
		packaging: String? = nil,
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
		self.orderId = orderId
		self.refExt = refExt
		self.customerRef = customerRef
		self.productToBatch = productToBatch
		self.weight = weight
		self.weightUnits = weightUnits
		self.volume = volume
		self.volumeUnits = volumeUnits
		self.packaging = packaging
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
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			orderId = try container.decode(String.self, forKey: .orderId)
			refExt = try container.decodeNonEmptyStringIfPresent(forKey: .refExt)
			customerRef = try container.decodeNonEmptyStringIfPresent(forKey: .customerRef)
			productToBatch = try container.decodeNonEmptyStringIfPresent(forKey: .productToBatch)
			weight = try container.decodeNonEmptyStringIfPresent(forKey: .weight)
			weightUnits = try container.decodeNonEmptyStringIfPresent(forKey: .weightUnits)
			volume = try container.decodeNonEmptyStringIfPresent(forKey: .volume)
			volumeUnits = try container.decodeNonEmptyStringIfPresent(forKey: .volumeUnits)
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

    public init(copying source: DolibarrOrderLine) {
        self.orderId = source.orderId
        self.refExt = source.refExt
        self.customerRef = source.customerRef
        self.productToBatch = source.productToBatch
        self.weight = source.weight
        self.weightUnits = source.weightUnits
        self.volume = source.volume
        self.volumeUnits = source.volumeUnits
        self.packaging = source.packaging
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrOrderLine) {
        self.orderId = source.orderId
        self.refExt = source.refExt
        self.customerRef = source.customerRef
        self.productToBatch = source.productToBatch
        self.weight = source.weight
        self.weightUnits = source.weightUnits
        self.volume = source.volume
        self.volumeUnits = source.volumeUnits
        self.packaging = source.packaging
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(orderId)
		hasher.combine(optional: refExt)
		hasher.combine(optional: customerRef)
		hasher.combine(optional: productToBatch)
		hasher.combine(optional: weight)
		hasher.combine(optional: weightUnits)
		hasher.combine(optional: volume)
		hasher.combine(optional: volumeUnits)
		hasher.combine(optional: packaging)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrOrderLine else { return false }
		return orderId == other.orderId
		&& refExt == other.refExt
		&& customerRef == other.customerRef
		&& productToBatch == other.productToBatch
		&& weight == other.weight
		&& weightUnits == other.weightUnits
		&& volume == other.volume
		&& volumeUnits == other.volumeUnits
		&& packaging == other.packaging
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(orderId, forKey: .orderId)
		try container.encodeIfPresent(refExt, forKey: .refExt)
		try container.encodeIfPresent(customerRef, forKey: .customerRef)
		try super.encode(to: encoder)
	}

}
