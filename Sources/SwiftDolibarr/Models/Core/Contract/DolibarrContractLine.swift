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
//  DolibarrContractLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 05/11/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single service line within a Dolibarr contract.
///
/// Each line references its parent contract via ``contractId`` and inherits
/// pricing, tax, and product details from ``CommonCommercialTransactionObjectLine``.
/// Unlike other commercial lines, a contract line has its own ``status`` and
/// planned and actual service dates.
///
/// - Note: Requires the **Contrat** module to be activated in Dolibarr.
/// - Note: The line `ref` returned by the API depends on the endpoint: the
/// product reference when embedded in a contract, the line ID from
/// `/contracts/{id}/lines`. Use ``productRef`` for the product reference.
/// - SeeAlso: ``DolibarrContract``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrContractLine: CommonCommercialTransactionObjectLine {

	// MARK: - Properties

	// Required

	/// Associated contract ID
	///
	/// - Mapped Dolibarr property: **fk_contrat**
	public var contractId: String

	/// Line status code
	///
	/// - Mapped Dolibarr property: **status** or **statut** (legacy)
	public var statusCode: String

	// Optional

	/// Actual service start date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_start_real**
	public var dateStartReal: Int?

	/// Actual service end date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_end_real**
	public var dateEndReal: Int?

	/// User ID who activated the service
	///
	/// - Mapped Dolibarr property: **fk_user_ouverture**
	public var userOpenId: String?

	/// User ID who closed the service
	///
	/// - Mapped Dolibarr property: **fk_user_cloture**
	public var userCloseId: String?

	/// Line comment
	///
	/// - Mapped Dolibarr property: **commentaire**
	public var comment: String?

	/// Unit buying price excluding tax, used to compute the margin
	///
	/// When it isn't sent, or is zero, Dolibarr sets it from the settings of the Margin module, also when updating a line.
	///
	/// - Mapped Dolibarr property: **pa_ht**
	public var buyPriceExclTax: String?

	/// Supplier price ID the buying price comes from
	///
	/// Sent under both names: Dolibarr returns **fk_fournprice** and reads it when adding a line,
	/// but reads **fk_fourn_price** when updating one, and clears the supplier price without it.
	///
	/// - Mapped Dolibarr property: **fk_fournprice**, and **fk_fourn_price** when updating a line
	/// - SeeAlso: ``DolibarrProductSupplierPrice``
	public var supplierPriceId: String?

	// Computed

	/// Associated contract line status type
	public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.contractLines.first(where: { $0.code == statusCode }) else { return .unknown }
		return status
	}

	/// Open service whose planned end date has passed
	///
	/// Dolibarr has no expired status code: the line stays open (`4`) and Dolibarr
	/// shows it as expired once its planned end date (``dateEnd``) is in the past.
	/// A line without a planned end date never expires.
	public var isExpired: Bool {
		guard statusCode == DolibarrObjectStatus.contractLineOpen.code, let dateEnded else { return false }
		return dateEnded < Date()
	}

	/// Unit buying price excluding tax as a number, `nil` when unset or the value can't be parsed
	public var buyPriceExclTaxValue: Double? {
		buyPriceExclTax.flatMap(Double.init)
	}

	/// Actual service start date
	public var dateStartedReal: Date? {
		guard let dateStartReal else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dateStartReal))
	}

	/// Actual service end date
	public var dateEndedReal: Date? {
		guard let dateEndReal else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dateEndReal))
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case contractId = "fk_contrat"
		case statusCode = "status"
		case statusCodeLegacy = "statut"
		case dateStartReal = "date_start_real"
		case dateEndReal = "date_end_real"
		case userOpenId = "fk_user_ouverture"
		case userCloseId = "fk_user_cloture"
		case comment = "commentaire"
		case buyPriceExclTax = "pa_ht"
		case supplierPriceId = "fk_fournprice"
		case supplierPriceIdUpdate = "fk_fourn_price"
		case descriptionFallback = "description"
	}

	// MARK: - Inits

	public init(
		contractId: String = "",
		statusCode: String = "0",
		dateStart: Int? = nil,
		dateStartReal: Int? = nil,
		dateEnd: Int? = nil,
		dateEndReal: Int? = nil,
		userOpenId: String? = nil,
		userCloseId: String? = nil,
		comment: String? = nil,
		buyPriceExclTax: String? = nil,
		supplierPriceId: String? = nil,
		unitId: String? = nil,
		productTypeCode: String? = nil,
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
		unitPriceInclTax: String? = nil,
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
		rang: String = ""
	) {
		self.contractId = contractId
		self.statusCode = statusCode
		self.dateStartReal = dateStartReal
		self.dateEndReal = dateEndReal
		self.userOpenId = userOpenId
		self.userCloseId = userCloseId
		self.comment = comment
		self.buyPriceExclTax = buyPriceExclTax
		self.supplierPriceId = supplierPriceId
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
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			contractId = try container.decode(MultiType.self, forKey: .contractId).stringValue
			if let status = try? container.decode(MultiType.self, forKey: .statusCode), !status.stringValue.isEmpty {
				statusCode = status.stringValue
			} else if let status = try? container.decode(MultiType.self, forKey: .statusCodeLegacy),
					  !status.stringValue.isEmpty {
				statusCode = status.stringValue
			} else {
				statusCode = ""
			}
			dateStartReal = try container.decodeIfPresent(MultiType.self, forKey: .dateStartReal)?.intValue
			dateEndReal = try container.decodeIfPresent(MultiType.self, forKey: .dateEndReal)?.intValue
			userOpenId = try container.decodeIdIfPresent(forKey: .userOpenId)
			userCloseId = try container.decodeIdIfPresent(forKey: .userCloseId)
			comment = try container.decodeIfPresent(String.self, forKey: .comment)
			buyPriceExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .buyPriceExclTax)
			supplierPriceId = try container.decodeIdIfPresent(forKey: .supplierPriceId)
			try super.init(from: decoder)
			if description == nil {
				description = try container.decodeIfPresent(String.self, forKey: .descriptionFallback)
			}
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

	public init(copying source: DolibarrContractLine) {
		self.contractId = source.contractId
		self.statusCode = source.statusCode
		self.dateStartReal = source.dateStartReal
		self.dateEndReal = source.dateEndReal
		self.userOpenId = source.userOpenId
		self.userCloseId = source.userCloseId
		self.comment = source.comment
		self.buyPriceExclTax = source.buyPriceExclTax
		self.supplierPriceId = source.supplierPriceId
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrContractLine) {
		self.contractId = source.contractId
		self.statusCode = source.statusCode
		self.dateStartReal = source.dateStartReal
		self.dateEndReal = source.dateEndReal
		self.userOpenId = source.userOpenId
		self.userCloseId = source.userCloseId
		self.comment = source.comment
		self.buyPriceExclTax = source.buyPriceExclTax
		self.supplierPriceId = source.supplierPriceId
		super.copy(source)
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(contractId)
		hasher.combine(statusCode)
		hasher.combine(optional: dateStartReal)
		hasher.combine(optional: dateEndReal)
		hasher.combine(optional: userOpenId)
		hasher.combine(optional: userCloseId)
		hasher.combine(optional: comment)
		hasher.combine(optional: buyPriceExclTax)
		hasher.combine(optional: supplierPriceId)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrContractLine else { return false }
		return contractId == other.contractId
		&& statusCode == other.statusCode
		&& dateStartReal == other.dateStartReal
		&& dateEndReal == other.dateEndReal
		&& userOpenId == other.userOpenId
		&& userCloseId == other.userCloseId
		&& comment == other.comment
		&& buyPriceExclTax == other.buyPriceExclTax
		&& supplierPriceId == other.supplierPriceId
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(contractId, forKey: .contractId)
		try container.encodeIfNotEmpty(statusCode, forKey: .statusCode)
		try container.encodeIfPresentAndNotZero(dateStartReal, forKey: .dateStartReal)
		try container.encodeIfPresentAndNotZero(dateEndReal, forKey: .dateEndReal)
		try container.encodeIfPresentAndNotEmpty(userOpenId, forKey: .userOpenId)
		try container.encodeIfPresentAndNotEmpty(userCloseId, forKey: .userCloseId)
		try container.encodeIfPresent(comment, forKey: .comment)
		try container.encodeIfPresent(buyPriceExclTax, forKey: .buyPriceExclTax)
		try container.encodeIfPresent(supplierPriceId, forKey: .supplierPriceId)
		try container.encodeIfPresent(supplierPriceId, forKey: .supplierPriceIdUpdate)
		try super.encode(to: encoder)
	}

}
