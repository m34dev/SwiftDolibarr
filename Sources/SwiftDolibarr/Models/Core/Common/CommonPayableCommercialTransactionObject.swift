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
//  CommonPayableCommercialTransactionObject.swift
//  SwiftDolibarr
//
//  Created by William Mead on 22/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// Base class for the commercial transactions with payment details: quotes, orders and invoices, customer and supplier.
///
/// Extends ``CommonCommercialTransactionObject`` with the payment method, payment terms and bank account.
///
/// Contracts and shipments don't have these fields: ``DolibarrContract`` and ``DolibarrShipment``
/// inherit from ``CommonCommercialTransactionObject`` directly.
///
/// ## Overview
///
/// Concrete subclasses are ``DolibarrQuote``, ``DolibarrOrder``, ``DolibarrInvoice``,
/// ``DolibarrSupplierOrder`` and ``DolibarrSupplierInvoice``.
///
/// ## Clearing the payment method and terms
///
/// Updating an object keeps the fields missing from the body, so a `nil` ID isn't cleared.
/// Set ``paymentMethodId`` or ``paymentTermsId`` to `"0"` to clear it. On ``DolibarrInvoice`` and
/// ``DolibarrSupplierInvoice``, an empty string is also sent and clears it. The other objects don't send
/// an empty string, which makes the update of a quote (Dolibarr v20) or an order (up to v23) fail.
///
/// - SeeAlso: ``CommonCommercialTransactionObject``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public class CommonPayableCommercialTransactionObject: CommonCommercialTransactionObject {

	// MARK: - Properties

	// Optional

	/// Payment method ID
	///
	/// - Mapped Dolibarr property: **mode_reglement_id**
	public var paymentMethodId: String?

	/// Payment terms ID
	///
	/// - Mapped Dolibarr property: **cond_reglement_id**
	public var paymentTermsId: String?

	/// ID of the bank account for the payment: the one a customer is asked to pay into, or a supplier is paid from
	///
	/// - Mapped Dolibarr property: **fk_account**
	/// - Note: On ``DolibarrQuote`` and ``DolibarrSupplierInvoice``, Dolibarr only saves it when creating the object.
	public var bankAccountId: String?

	// Read-only, never encoded

	/// Payment method code, such as `VIR`
	///
	/// - Mapped Dolibarr property: **mode_reglement_code**
	/// - Note: Read-only, never encoded. Filled in by Dolibarr from ``paymentMethodId``.
	public var paymentMethodCode: String?

	/// Payment terms code, such as `30D`
	///
	/// - Mapped Dolibarr property: **cond_reglement_code**
	/// - Note: Read-only, never encoded. Filled in by Dolibarr from ``paymentTermsId``.
	public var paymentTermsCode: String?

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case paymentMethodId = "mode_reglement_id"
		case paymentTermsId = "cond_reglement_id"
		case bankAccountId = "fk_account"
		case paymentMethodCode = "mode_reglement_code"
		case paymentTermsCode = "cond_reglement_code"
	}

	// MARK: - Inits

	public init(
		paymentMethodId: String? = nil,
		paymentTermsId: String? = nil,
		bankAccountId: String? = nil,
		paymentMethodCode: String? = nil,
		paymentTermsCode: String? = nil,
		thirdPartyId: String = "",
		statusCode: String = "",
		ref: String = "",
		totalExclTax: String = "0.00",
		totalTax: String = "0.00",
		totalInclTax: String = "0.00",
		multicurrencyCode: String? = nil,
		projectId: String? = nil,
		linkedObjectsIds: [String: [String: String]]? = nil,
		refExt: String? = nil,
		multicurrencyRate: String? = nil,
		multicurrencyTotalExclTax: String? = nil,
		multicurrencyTotalTax: String? = nil,
		multicurrencyTotalInclTax: String? = nil,
		totalLocalTax1: String? = nil,
		totalLocalTax2: String? = nil,
		incotermsId: String? = nil,
		incotermsLocation: String? = nil,
		incotermsLabel: String? = nil,
		pdfModel: String? = nil,
		lastMainDoc: String? = nil,
		id: String = "",
		entityId: String? = nil,
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil,
		creationTimestamp: Int? = nil,
		modificationTimestamp: Int? = nil,
		validationTimestamp: Int? = nil,
		creationUserId: String? = nil,
		modificationUserId: String? = nil,
		validationUserId: String? = nil
	) {
		self.paymentMethodId = paymentMethodId
		self.paymentTermsId = paymentTermsId
		self.bankAccountId = bankAccountId
		self.paymentMethodCode = paymentMethodCode
		self.paymentTermsCode = paymentTermsCode
		super.init(
			thirdPartyId: thirdPartyId,
			statusCode: statusCode,
			ref: ref,
			totalExclTax: totalExclTax,
			totalTax: totalTax,
			totalInclTax: totalInclTax,
			multicurrencyCode: multicurrencyCode,
			projectId: projectId,
			linkedObjectsIds: linkedObjectsIds,
			refExt: refExt,
			multicurrencyRate: multicurrencyRate,
			multicurrencyTotalExclTax: multicurrencyTotalExclTax,
			multicurrencyTotalTax: multicurrencyTotalTax,
			multicurrencyTotalInclTax: multicurrencyTotalInclTax,
			totalLocalTax1: totalLocalTax1,
			totalLocalTax2: totalLocalTax2,
			incotermsId: incotermsId,
			incotermsLocation: incotermsLocation,
			incotermsLabel: incotermsLabel,
			pdfModel: pdfModel,
			lastMainDoc: lastMainDoc,
			id: id,
			entityId: entityId,
			arrayOptions: arrayOptions,
			notePublic: notePublic,
			notePrivate: notePrivate,
			creationTimestamp: creationTimestamp,
			modificationTimestamp: modificationTimestamp,
			validationTimestamp: validationTimestamp,
			creationUserId: creationUserId,
			modificationUserId: modificationUserId,
			validationUserId: validationUserId
		)
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			// A string, or a number when Dolibarr casts the value. An empty string is kept as it is
			self.paymentMethodId = try container.decodeIfPresent(MultiType.self, forKey: .paymentMethodId)?.stringValue
			self.paymentTermsId = try container.decodeIfPresent(MultiType.self, forKey: .paymentTermsId)?.stringValue
			self.bankAccountId = try container.decodeIdIfPresent(forKey: .bankAccountId)
			self.paymentMethodCode = try container.decodeNonEmptyStringIfPresent(forKey: .paymentMethodCode)
			self.paymentTermsCode = try container.decodeNonEmptyStringIfPresent(forKey: .paymentTermsCode)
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

	public init(copying source: CommonPayableCommercialTransactionObject) {
		self.paymentMethodId = source.paymentMethodId
		self.paymentTermsId = source.paymentTermsId
		self.bankAccountId = source.bankAccountId
		self.paymentMethodCode = source.paymentMethodCode
		self.paymentTermsCode = source.paymentTermsCode
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: CommonPayableCommercialTransactionObject) {
		self.paymentMethodId = source.paymentMethodId
		self.paymentTermsId = source.paymentTermsId
		self.bankAccountId = source.bankAccountId
		self.paymentMethodCode = source.paymentMethodCode
		self.paymentTermsCode = source.paymentTermsCode
		super.copy(source)
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(optional: paymentMethodId)
		hasher.combine(optional: paymentTermsId)
		hasher.combine(optional: bankAccountId)
		hasher.combine(optional: paymentMethodCode)
		hasher.combine(optional: paymentTermsCode)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? CommonPayableCommercialTransactionObject else { return false }
		return paymentMethodId == other.paymentMethodId
		&& paymentTermsId == other.paymentTermsId
		&& bankAccountId == other.bankAccountId
		&& paymentMethodCode == other.paymentMethodCode
		&& paymentTermsCode == other.paymentTermsCode
		&& super.isEqual(to: other)
	}

	// MARK: - Encoding helpers

	/// Encodes ``paymentMethodId``, ``paymentTermsId`` and ``bankAccountId``.
	///
	/// ``encode(to:)`` doesn't send them: subclasses call this in their own `encode(to:)`, as they don't handle an empty
	/// string the same way. For invoices, Dolibarr casts an empty payment method or terms ID to `0`, which clears it.
	/// For quotes (v20) and orders (up to v23), it ends up in the SQL query as it is, and the update fails.
	///
	/// - Parameter includingEmptyValues: Whether to send an empty string, or leave the key out
	final func encodePaymentDetails(to encoder: any Encoder, includingEmptyValues: Bool) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		if includingEmptyValues {
			try container.encodeIfPresent(paymentMethodId, forKey: .paymentMethodId)
			try container.encodeIfPresent(paymentTermsId, forKey: .paymentTermsId)
			try container.encodeIfPresent(bankAccountId, forKey: .bankAccountId)
		} else {
			try container.encodeIfPresentAndNotEmpty(paymentMethodId, forKey: .paymentMethodId)
			try container.encodeIfPresentAndNotEmpty(paymentTermsId, forKey: .paymentTermsId)
			try container.encodeIfPresentAndNotEmpty(bankAccountId, forKey: .bankAccountId)
		}
	}

}
