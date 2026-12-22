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
//  DolibarrQuote.swift
//  SwiftDolibarr
//
//  Created by William Mead on 11/08/2025.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr quote (commercial proposal) object.
///
/// Maps to the Dolibarr `/proposals` REST API endpoint. Inherits common commercial
/// transaction properties such as third-party ID, totals, and status from
/// ``CommonCommercialTransactionObject``.
///
/// ## Overview
///
/// Each quote has a ``status``, an array of ``DolibarrQuoteLine`` items,
/// and optional validity, delivery, payment, and shipping details.
///
/// ``bankAccountId``, ``warehouseId``, the incoterms and ``multicurrencyRate`` are only saved when
/// creating the quote: `PUT /proposals/{id}` ignores them.
///
/// - Note: Requires the **Propal** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrQuoteLine``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrQuote: CommonCommercialTransactionObject {

	// MARK: - Properties

	// Required

	/// Quote lines
	public var lines: [DolibarrQuoteLine]

	// Optional

	/// Quote client reference
	///
	/// - Mapped Dolibarr property: **ref_client**
	public var clientRef: String?

	/// Quote creation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **datep**
	public var dateP: Int

	/// Quote validation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **datev**
	public var dateV: Int?

	/// Quote validity end date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **fin_validite**
	public var validityEndDate: Int?

	/// Quote delivery date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **delivery_date**
	public var deliveryDate: Int?

	/// Quote signature date (Unix timestamp), set when the quote is closed as signed or refused
	///
	/// - Mapped Dolibarr property: **date_signature**
	/// - Note: Read-only, never encoded.
	public var dateSignature: Int?

	/// Quote closing date (Unix timestamp), set when the quote is closed as signed or refused
	///
	/// - Mapped Dolibarr property: **date_cloture**
	/// - Note: Read-only, never encoded. Returned by Dolibarr v23+.
	public var dateClose: Int?

	/// ID of the user who closed the quote
	///
	/// - Mapped Dolibarr property: **user_closing_id**
	/// - Note: Read-only, never encoded.
	public var userCloseId: String?

	/// Quote PDF model name
	///
	/// - Mapped Dolibarr property: **model_pdf**
	public var pdfModel: String?

	/// Quote last generated main document path
	///
	/// - Mapped Dolibarr property: **last_main_doc**
	public var lastMainDoc: String?

	/// Quote author user ID
	///
	/// - Mapped Dolibarr property: **user_author_id**
	public var userAuthorId: String

	/// Quote payment method ID
	///
	/// - Mapped Dolibarr property: **mode_reglement_id**
	public var paymentMethodId: String?

	/// Quote payment terms ID
	///
	/// - Mapped Dolibarr property: **cond_reglement_id**
	public var paymentTermsId: String?

	/// Quote deposit percentage, from payment terms that require a deposit
	///
	/// - Mapped Dolibarr property: **deposit_percent**
	public var depositPercent: String?

	/// Quote bank account ID
	///
	/// - Mapped Dolibarr property: **fk_account**
	/// - Note: Only saved when creating the quote: `PUT /proposals/{id}` ignores it.
	public var bankAccountId: String?

	/// Quote availability ID
	///
	/// - Mapped Dolibarr property: **availability_id**
	public var availabilityId: String?

	/// Quote shipping method ID
	///
	/// - Mapped Dolibarr property: **shipping_method_id**
	public var shippingMethodId: String?

	/// Quote default warehouse ID
	///
	/// - Mapped Dolibarr property: **warehouse_id**
	/// - Note: Only saved when creating the quote: `PUT /proposals/{id}` ignores it.
	public var warehouseId: String?

	/// Quote source reason ID
	///
	/// - Mapped Dolibarr property: **demand_reason_id**
	public var sourceReasonId: String?

	/// Quote external contact IDs
	///
	/// - Mapped Dolibarr property: **contacts_ids**
	public var externalContactIds: [String]?

	/// Quote internal contact (user) IDs
	///
	/// - Mapped Dolibarr property: **contacts_ids_internal**
	/// - Note: Read-only, never encoded. Returned by `GET /proposals/{id}` with `contact_list`.
	public var internalContactIds: [String]?

	// Computed

	/// ID of the user who created the quote
	override public var createdByUserId: String? {
		super.createdByUserId ?? Self.userId(userAuthorId)
	}

	/// Quote date
	///
	/// - Note: Renamed from `dateCreated`, which now holds the record creation date (`date_creation`).
	public var dateQuoted: Date {
		Date(timeIntervalSince1970: TimeInterval(dateP))
	}

	/// Quote validation date
	override public var dateValidated: Date? {
		Self.date(from: dateV) ?? super.dateValidated
	}

	/// Quote validity end date
	public var dateValidityEnd: Date? {
		guard let validityEndDate else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(validityEndDate))
	}

	/// Quote planned delivery date
	public var dateDelivery: Date? {
		guard let deliveryDate else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(deliveryDate))
	}

	/// Quote signature date
	public var dateSigned: Date? {
		Self.date(from: dateSignature)
	}

	/// Quote closing date
	public var dateClosed: Date? {
		Self.date(from: dateClose)
	}

	/// Quote deposit percentage as a number, `nil` when unset or the value can't be parsed
	public var depositPercentValue: Double? {
		depositPercent.flatMap(Double.init)
	}

	/// Associated quote status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.quotes.first(where: { $0.code == statusCode }) else { return .unknown }
		return status
	}

	// MARK: - Enums

	enum Errors: String, Error {
		case createQuote = "Unable to create quote"
		case readQuote = "Unable to read quote"
		case readQuotes = "Unable to read quotes"
		case updateQuote = "Unable to update quote"
		case updateQuoteStatus = "Unable to update quote status"
		case routeNotFound = "Route not found"
		case readExternalContacts = "Unable to read external contacts"
	}

	enum CodingKeys: String, CodingKey {
		case lines
		case clientRef = "ref_client"
		case dateP = "datep"
		case dateV = "datev"
		case validityEndDate = "fin_validite"
		case deliveryDate = "delivery_date"
		case dateSignature = "date_signature"
		case dateClose = "date_cloture"
		case userCloseId = "user_closing_id"
		case pdfModel = "model_pdf"
		case lastMainDoc = "last_main_doc"
		case userAuthorId = "user_author_id"
		case paymentMethodId = "mode_reglement_id"
		case paymentTermsId = "cond_reglement_id"
		case depositPercent = "deposit_percent"
		case bankAccountId = "fk_account"
		case availabilityId = "availability_id"
		case shippingMethodId = "shipping_method_id"
		case warehouseId = "warehouse_id"
		case sourceReasonId = "demand_reason_id"
		case externalContactIds = "contacts_ids"
		case internalContactIds = "contacts_ids_internal"
	}

	// MARK: - Inits

	public init(
		lines: [DolibarrQuoteLine] = [],
		clientRef: String? = nil,
		refExt: String? = nil,
		dateP: Int = 0,
		dateV: Int? = nil,
		validityEndDate: Int? = nil,
		deliveryDate: Int? = nil,
		dateSignature: Int? = nil,
		dateClose: Int? = nil,
		userCloseId: String? = nil,
		pdfModel: String? = nil,
		lastMainDoc: String? = nil,
		userAuthorId: String = "",
		paymentMethodId: String? = nil,
		paymentTermsId: String? = nil,
		depositPercent: String? = nil,
		bankAccountId: String? = nil,
		availabilityId: String? = nil,
		shippingMethodId: String? = nil,
		warehouseId: String? = nil,
		incotermsId: String? = nil,
		incotermsLocation: String? = nil,
		incotermsLabel: String? = nil,
		sourceReasonId: String? = nil,
		multicurrencyRate: String? = nil,
		multicurrencyTotalExclTax: String? = nil,
		multicurrencyTotalTax: String? = nil,
		multicurrencyTotalInclTax: String? = nil,
		externalContactIds: [String]? = nil,
		internalContactIds: [String]? = nil,
		thirdPartyId: String = "",
		statusCode: String = "",
		ref: String = "",
		totalExclTax: String = "0.00",
		totalTax: String = "0.00",
		totalInclTax: String = "0.00",
		multicurrencyCode: String? = nil,
		projectId: String? = nil,
		id: String = "",
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil
	) {
		self.lines = lines
		self.clientRef = clientRef
		self.dateP = dateP
		self.dateV = dateV
		self.validityEndDate = validityEndDate
		self.deliveryDate = deliveryDate
		self.dateSignature = dateSignature
		self.dateClose = dateClose
		self.userCloseId = userCloseId
		self.pdfModel = pdfModel
		self.lastMainDoc = lastMainDoc
		self.userAuthorId = userAuthorId
		self.paymentMethodId = paymentMethodId
		self.paymentTermsId = paymentTermsId
		self.depositPercent = depositPercent
		self.bankAccountId = bankAccountId
		self.availabilityId = availabilityId
		self.shippingMethodId = shippingMethodId
		self.warehouseId = warehouseId
		self.sourceReasonId = sourceReasonId
		self.externalContactIds = externalContactIds
		self.internalContactIds = internalContactIds
		super.init(
			thirdPartyId: thirdPartyId,
			statusCode: statusCode,
			ref: ref,
			totalExclTax: totalExclTax,
			totalTax: totalTax,
			totalInclTax: totalInclTax,
			multicurrencyCode: multicurrencyCode,
			projectId: projectId,
			refExt: refExt,
			multicurrencyRate: multicurrencyRate,
			multicurrencyTotalExclTax: multicurrencyTotalExclTax,
			multicurrencyTotalTax: multicurrencyTotalTax,
			multicurrencyTotalInclTax: multicurrencyTotalInclTax,
			incotermsId: incotermsId,
			incotermsLocation: incotermsLocation,
			incotermsLabel: incotermsLabel,
			id: id,
			arrayOptions: arrayOptions,
			notePublic: notePublic,
			notePrivate: notePrivate
		)
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.lines = try container.decode([DolibarrQuoteLine].self, forKey: .lines)
			self.clientRef = try container.decodeIfPresent(String.self, forKey: .clientRef)
			self.dateP = try container.decodeTimestampIfPresent(forKey: .dateP) ?? 0
			self.dateV = try container.decodeTimestampIfPresent(forKey: .dateV)
			self.validityEndDate = try container.decodeTimestampIfPresent(forKey: .validityEndDate)
			self.deliveryDate = try container.decodeTimestampIfPresent(forKey: .deliveryDate)
			self.dateSignature = try container.decodeTimestampIfPresent(forKey: .dateSignature)
			self.dateClose = try container.decodeTimestampIfPresent(forKey: .dateClose)
			self.userCloseId = try container.decodeIdIfPresent(forKey: .userCloseId)
			self.pdfModel = try container.decodeIfPresent(String.self, forKey: .pdfModel)
			self.lastMainDoc = try container.decodeIfPresent(String.self, forKey: .lastMainDoc)
			self.userAuthorId = try container.decode(MultiType.self, forKey: .userAuthorId).stringValue
			self.paymentMethodId = try container.decodeIfPresent(MultiType.self, forKey: .paymentMethodId)?.stringValue
			self.paymentTermsId = try container.decodeIfPresent(MultiType.self, forKey: .paymentTermsId)?.stringValue
			self.depositPercent = try container.decodeNonEmptyStringIfPresent(forKey: .depositPercent)
			self.bankAccountId = try container.decodeIdIfPresent(forKey: .bankAccountId)
			self.availabilityId = try container.decodeIfPresent(MultiType.self, forKey: .availabilityId)?.stringValue
			self.shippingMethodId = try container.decodeIfPresent(MultiType.self, forKey: .shippingMethodId)?.stringValue
			self.warehouseId = try container.decodeIdIfPresent(forKey: .warehouseId)
			self.sourceReasonId = try container.decodeIfPresent(MultiType.self, forKey: .sourceReasonId)?.stringValue
			self.externalContactIds = try container.decodeIfPresent([MultiType].self, forKey: .externalContactIds)?.map(\.stringValue)
			self.internalContactIds = try container.decodeIfPresent([MultiType].self, forKey: .internalContactIds)?.map(\.stringValue)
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

    public init(copying source: DolibarrQuote) {
        self.lines = source.lines
        self.clientRef = source.clientRef
        self.dateP = source.dateP
        self.dateV = source.dateV
        self.validityEndDate = source.validityEndDate
        self.deliveryDate = source.deliveryDate
        self.dateSignature = source.dateSignature
        self.dateClose = source.dateClose
        self.userCloseId = source.userCloseId
        self.pdfModel = source.pdfModel
        self.lastMainDoc = source.lastMainDoc
        self.userAuthorId = source.userAuthorId
        self.paymentMethodId = source.paymentMethodId
        self.paymentTermsId = source.paymentTermsId
        self.depositPercent = source.depositPercent
        self.bankAccountId = source.bankAccountId
        self.availabilityId = source.availabilityId
        self.shippingMethodId = source.shippingMethodId
        self.warehouseId = source.warehouseId
        self.sourceReasonId = source.sourceReasonId
        self.externalContactIds = source.externalContactIds
        self.internalContactIds = source.internalContactIds
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrQuote) {
        self.lines = source.lines
        self.clientRef = source.clientRef
        self.dateP = source.dateP
        self.dateV = source.dateV
        self.validityEndDate = source.validityEndDate
        self.deliveryDate = source.deliveryDate
        self.dateSignature = source.dateSignature
        self.dateClose = source.dateClose
        self.userCloseId = source.userCloseId
        self.pdfModel = source.pdfModel
        self.lastMainDoc = source.lastMainDoc
        self.userAuthorId = source.userAuthorId
        self.paymentMethodId = source.paymentMethodId
        self.paymentTermsId = source.paymentTermsId
        self.depositPercent = source.depositPercent
        self.bankAccountId = source.bankAccountId
        self.availabilityId = source.availabilityId
        self.shippingMethodId = source.shippingMethodId
        self.warehouseId = source.warehouseId
        self.sourceReasonId = source.sourceReasonId
        self.externalContactIds = source.externalContactIds
        self.internalContactIds = source.internalContactIds
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(lines)
		hasher.combine(optional: clientRef)
		hasher.combine(dateP)
		hasher.combine(optional: dateV)
		hasher.combine(optional: validityEndDate)
		hasher.combine(optional: deliveryDate)
		hasher.combine(optional: dateSignature)
		hasher.combine(optional: dateClose)
		hasher.combine(optional: userCloseId)
		hasher.combine(optional: pdfModel)
		hasher.combine(optional: lastMainDoc)
		hasher.combine(userAuthorId)
		hasher.combine(optional: paymentMethodId)
		hasher.combine(optional: paymentTermsId)
		hasher.combine(optional: depositPercent)
		hasher.combine(optional: bankAccountId)
		hasher.combine(optional: availabilityId)
		hasher.combine(optional: shippingMethodId)
		hasher.combine(optional: warehouseId)
		hasher.combine(optional: sourceReasonId)
		hasher.combine(optional: externalContactIds)
		hasher.combine(optional: internalContactIds)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrQuote else { return false }
		return lines == other.lines
		&& clientRef == other.clientRef
		&& dateP == other.dateP
		&& dateV == other.dateV
		&& validityEndDate == other.validityEndDate
		&& deliveryDate == other.deliveryDate
		&& dateSignature == other.dateSignature
		&& dateClose == other.dateClose
		&& userCloseId == other.userCloseId
		&& pdfModel == other.pdfModel
		&& lastMainDoc == other.lastMainDoc
		&& userAuthorId == other.userAuthorId
		&& paymentMethodId == other.paymentMethodId
		&& paymentTermsId == other.paymentTermsId
		&& depositPercent == other.depositPercent
		&& bankAccountId == other.bankAccountId
		&& availabilityId == other.availabilityId
		&& shippingMethodId == other.shippingMethodId
		&& warehouseId == other.warehouseId
		&& sourceReasonId == other.sourceReasonId
		&& externalContactIds == other.externalContactIds
		&& internalContactIds == other.internalContactIds
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(lines, forKey: .lines)
		try container.encodeIfPresent(clientRef, forKey: .clientRef)
		try container.encodeIfPresentAndNotZero(dateP, forKey: .dateP)
		try container.encodeIfPresent(dateV, forKey: .dateV)
		try container.encodeIfPresent(validityEndDate, forKey: .validityEndDate)
		try container.encodeIfPresent(deliveryDate, forKey: .deliveryDate)
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		try container.encodeIfPresent(lastMainDoc, forKey: .lastMainDoc)
		try container.encodeIfNotEmpty(userAuthorId, forKey: .userAuthorId)
		try container.encodeIfPresentAndNotEmpty(paymentMethodId, forKey: .paymentMethodId)
		try container.encodeIfPresentAndNotEmpty(paymentTermsId, forKey: .paymentTermsId)
		try container.encodeIfPresentAndNotEmpty(depositPercent, forKey: .depositPercent)
		try container.encodeIfPresentAndNotEmpty(bankAccountId, forKey: .bankAccountId)
		try container.encodeIfPresentAndNotEmpty(availabilityId, forKey: .availabilityId)
		try container.encodeIfPresentAndNotEmpty(shippingMethodId, forKey: .shippingMethodId)
		try container.encodeIfPresentAndNotEmpty(warehouseId, forKey: .warehouseId)
		try container.encodeIfPresentAndNotEmpty(sourceReasonId, forKey: .sourceReasonId)
		try encodeRefExt(to: encoder)
		try encodeIncoterms(to: encoder)
		try encodeMulticurrencyRate(to: encoder)
		try super.encode(to: encoder)
	}

}
