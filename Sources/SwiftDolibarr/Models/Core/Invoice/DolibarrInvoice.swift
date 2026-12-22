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
//  DolibarrInvoice.swift
//  SwiftDolibarr
//
//  Created by William Mead on 18/02/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr invoice object.
///
/// Maps to the Dolibarr `/invoices` REST API endpoint. Inherits common commercial
/// transaction properties such as third-party ID and totals from
/// ``CommonCommercialTransactionObject``.
///
/// ## Overview
///
/// Each invoice has a ``type`` (standard, replacement, credit note, etc.),
/// a ``status``, and an array of ``DolibarrInvoiceLine`` items. The ``close``
/// property provides the reason when an invoice has been closed.
///
/// ## Point of sale
///
/// Invoices made at a point of sale (the TakePOS or the older CashDesk module) record the
/// module in ``moduleSource`` and the terminal in ``posSource``: ``isPointOfSale`` tells them
/// apart from the invoices made on the invoice card. Filter the list of invoices on them with
/// `sqlfilters`, such as `(t.module_source:=:'takepos')`.
///
/// - Note: Requires the **Facture** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrInvoiceLine``
/// - SeeAlso: ``DolibarrInvoiceType``
/// - SeeAlso: ``DolibarrInvoiceClose``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrInvoice: CommonCommercialTransactionObject {

	// MARK: - Properties

	// Required

	/// Invoice date (Unix timestamp)
	public var date: Int

	/// Invoice type code
	///
	/// - Mapped Dolibarr property: **type**
	public var typeCode: String

	/// Invoice paid code
	///
	/// - Mapped Dolibarr property: **paye**
	public var paidCode: String

	/// Invoice lines
	public var lines: [DolibarrInvoiceLine]

	// Optional

	/// Invoice client reference
	///
	/// - Mapped Dolibarr property: **ref_client**
	public var customerRef: String?

	/// Invoice payment due date (Unix timestamp), only sent on creation
	///
	/// When it isn't set on creation, Dolibarr computes it from the payment terms.
	/// It isn't sent on update: Dolibarr v20+ computes it again from the payment terms, which the body
	/// always sends, and applies the fields in the order it reads them, which `JSONEncoder` doesn't keep.
	///
	/// - Mapped Dolibarr property: **date_lim_reglement**
	public var dueDate: Int?

	/// Bank account ID the customer is asked to pay into
	///
	/// - Mapped Dolibarr property: **fk_account**
	public var bankAccountId: String?

	/// Source invoice ID of a replacement invoice or a credit note, can't be changed once the invoice is validated
	///
	/// - Mapped Dolibarr property: **fk_facture_source**
	public var sourceInvoiceId: String?

	/// Invoice payment method ID
	///
	/// - Mapped Dolibarr property: **mode_reglement_id**
	public var paymentMethodId: String?

	/// Invoice payment terms ID
	///
	/// - Mapped Dolibarr property: **cond_reglement_id**
	public var paymentTermsId: String?

	/// Invoice source reason ID
	///
	/// - Mapped Dolibarr property: **demand_reason_id**
	public var sourceReasonId: String?

	/// Invoice external contact IDs
	///
	/// - Mapped Dolibarr property: **contacts_ids**
	public var externalContactIds: [String]?

	/// Invoice close code
	///
	/// - Mapped Dolibarr property: **close_code**
	public var closeCode: String?

	/// Invoice close note
	///
	/// - Mapped Dolibarr property: **close_note**
	public var closeNote: String?

	/// Point of sale module the invoice was made with, such as `takepos` or `cashdesk`,
	/// `nil` for an invoice not made at a point of sale
	///
	/// - Mapped Dolibarr property: **module_source**
	public var moduleSource: String?

	/// Point of sale terminal the invoice was made on, such as `1`
	///
	/// - Mapped Dolibarr property: **pos_source**
	public var posSource: String?

	// Read-only

	/// Number of times the point of sale printed the receipt (Dolibarr v23+), read-only
	///
	/// - Mapped Dolibarr property: **pos_print_counter**
	public var posPrintCount: Int?

	/// Total of the payments on the invoice, read-only
	///
	/// - Mapped Dolibarr property: **totalpaid**
	public var totalPaid: String?

	/// Total of the credit notes used on the invoice, read-only
	///
	/// - Mapped Dolibarr property: **totalcreditnotes**
	public var totalCreditNotes: String?

	/// Total of the deposits used on the invoice, read-only
	///
	/// - Mapped Dolibarr property: **totaldeposits**
	public var totalDeposits: String?

	/// Remaining amount to pay: total incl. tax minus payments, credit notes and deposits, read-only
	///
	/// - Mapped Dolibarr property: **remaintopay**
	public var remainToPay: String?

	// Computed

	/// Total of the payments as a number
	public var totalPaidValue: Double? {
		totalPaid.flatMap(Double.init)
	}

	/// Total of the credit notes used as a number
	public var totalCreditNotesValue: Double? {
		totalCreditNotes.flatMap(Double.init)
	}

	/// Total of the deposits used as a number
	public var totalDepositsValue: Double? {
		totalDeposits.flatMap(Double.init)
	}

	/// Remaining amount to pay as a number
	public var remainToPayValue: Double? {
		remainToPay.flatMap(Double.init)
	}

	/// Invoice payment due date
	public var dateDue: Date? {
		Self.date(from: dueDate)
	}

	/// Whether the invoice was made at a point of sale
	public var isPointOfSale: Bool {
		!(moduleSource ?? "").isEmpty
	}

	/// Invoice date
	public var dateInvoiced: Date {
		Date(timeIntervalSince1970: TimeInterval(date))
	}

	/// Associated invoice status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.invoices.first(where: { $0.code == statusCode }) else { return .unknown }
		return status
	}

	/// Associated invoice type
	public var type: DolibarrInvoiceType {
		guard let type = DolibarrInvoiceType.allTypes.first(where: { $0.code == typeCode }) else { return .unknown }
		return type
	}

	/// Associated invoice close reason
	public var close: DolibarrInvoiceClose? {
		guard let close = DolibarrInvoiceClose.allClose.first(where: { $0.code == closeCode }) else { return .unknown }
		return close
	}

	// Deprecated

	@available(*, deprecated, renamed: "customerRef")
	public var clientRef: String? {
		get { customerRef }
		set { customerRef = newValue }
	}

	@available(*, deprecated, renamed: "validationTimestamp")
	public var dateValidation: Int? {
		get { validationTimestamp }
		set { validationTimestamp = newValue }
	}

	@available(*, deprecated, renamed: "creationUserId")
	public var userAuthorId: String? {
		get { creationUserId }
		set { creationUserId = newValue }
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case lines
		case customerRef = "ref_client"
		case date
		case dueDate = "date_lim_reglement"
		case bankAccountId = "fk_account"
		case sourceInvoiceId = "fk_facture_source"
		case paymentMethodId = "mode_reglement_id"
		case paymentTermsId = "cond_reglement_id"
		case sourceReasonId = "demand_reason_id"
		case externalContactIds = "contacts_ids"
		case typeCode = "type"
		case paidCode = "paye"
		case closeCode = "close_code"
		case closeNote = "close_note"
		case moduleSource = "module_source"
		case posSource = "pos_source"
		case posPrintCount = "pos_print_counter"
		case totalPaid = "totalpaid"
		case totalCreditNotes = "totalcreditnotes"
		case totalDeposits = "totaldeposits"
		case remainToPay = "remaintopay"
	}

	// MARK: - Inits

	public init(
		date: Int = 0,
		typeCode: String = "0",
		paidCode: String = "0",
		lines: [DolibarrInvoiceLine] = [],
		customerRef: String? = nil,
		refExt: String? = nil,
		dueDate: Int? = nil,
		bankAccountId: String? = nil,
		sourceInvoiceId: String? = nil,
		pdfModel: String? = nil,
		lastMainDoc: String? = nil,
		paymentMethodId: String? = nil,
		paymentTermsId: String? = nil,
		sourceReasonId: String? = nil,
		externalContactIds: [String]? = nil,
		closeCode: String? = nil,
		closeNote: String? = nil,
		moduleSource: String? = nil,
		posSource: String? = nil,
		posPrintCount: Int? = nil,
		totalPaid: String? = nil,
		totalCreditNotes: String? = nil,
		totalDeposits: String? = nil,
		remainToPay: String? = nil,
		multicurrencyRate: String? = nil,
		multicurrencyTotalExclTax: String? = nil,
		multicurrencyTotalTax: String? = nil,
		multicurrencyTotalInclTax: String? = nil,
		totalLocalTax1: String? = nil,
		totalLocalTax2: String? = nil,
		incotermsId: String? = nil,
		incotermsLocation: String? = nil,
		incotermsLabel: String? = nil,
		thirdPartyId: String = "",
		statusCode: String = "0",
		ref: String = "",
		totalExclTax: String = "0.00",
		totalTax: String = "0.00",
		totalInclTax: String = "0.00",
		multicurrencyCode: String? = nil,
		projectId: String? = nil,
		linkedObjectsIds: [String: [String: String]]? = nil,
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
		self.date = date
		self.typeCode = typeCode
		self.paidCode = paidCode
		self.lines = lines
		self.customerRef = customerRef
		self.dueDate = dueDate
		self.bankAccountId = bankAccountId
		self.sourceInvoiceId = sourceInvoiceId
		self.paymentMethodId = paymentMethodId
		self.paymentTermsId = paymentTermsId
		self.sourceReasonId = sourceReasonId
		self.externalContactIds = externalContactIds
		self.closeCode = closeCode
		self.closeNote = closeNote
		self.moduleSource = moduleSource
		self.posSource = posSource
		self.posPrintCount = posPrintCount
		self.totalPaid = totalPaid
		self.totalCreditNotes = totalCreditNotes
		self.totalDeposits = totalDeposits
		self.remainToPay = remainToPay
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
			self.date = try container.decodeTimestampIfPresent(forKey: .date) ?? 0
			self.typeCode = try container.decode(MultiType.self, forKey: .typeCode).stringValue
			self.paidCode = try container.decode(MultiType.self, forKey: .paidCode).stringValue
			self.lines = try container.decodeIfPresent([DolibarrInvoiceLine].self, forKey: .lines) ?? []
			self.customerRef = try container.decodeIfPresent(MultiType.self, forKey: .customerRef)?.stringValue
			self.dueDate = try container.decodeTimestampIfPresent(forKey: .dueDate)
			self.bankAccountId = try container.decodeIdIfPresent(forKey: .bankAccountId)
			self.sourceInvoiceId = try container.decodeIdIfPresent(forKey: .sourceInvoiceId)
			self.paymentMethodId = try container.decodeIfPresent(String.self, forKey: .paymentMethodId)
			self.paymentTermsId = try container.decodeIfPresent(String.self, forKey: .paymentTermsId)
			self.sourceReasonId = try container.decodeIfPresent(MultiType.self, forKey: .sourceReasonId)?.stringValue
			self.externalContactIds = try container.decodeIfPresent([MultiType].self, forKey: .externalContactIds)?.map(\.stringValue)
			self.closeCode = try container.decodeIfPresent(MultiType.self, forKey: .closeCode)?.stringValue
			self.closeNote = try container.decodeIfPresent(MultiType.self, forKey: .closeNote)?.stringValue
			// An invoice not made at a point of sale has an empty module and terminal
			self.moduleSource = try container.decodeNonEmptyStringIfPresent(forKey: .moduleSource)
			self.posSource = try container.decodeNonEmptyStringIfPresent(forKey: .posSource)
			self.posPrintCount = try container.decodeIfPresent(MultiType.self, forKey: .posPrintCount)?.intValue
			self.totalPaid = try container.decodeIfPresent(MultiType.self, forKey: .totalPaid)?.stringValue
			self.totalCreditNotes = try container.decodeIfPresent(MultiType.self, forKey: .totalCreditNotes)?.stringValue
			self.totalDeposits = try container.decodeIfPresent(MultiType.self, forKey: .totalDeposits)?.stringValue
			self.remainToPay = try container.decodeIfPresent(MultiType.self, forKey: .remainToPay)?.stringValue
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

	public init(copying source: DolibarrInvoice) {
		self.date = source.date
		self.typeCode = source.typeCode
		self.paidCode = source.paidCode
		self.lines = source.lines.map { DolibarrInvoiceLine(copying: $0) }
		self.customerRef = source.customerRef
		self.dueDate = source.dueDate
		self.bankAccountId = source.bankAccountId
		self.sourceInvoiceId = source.sourceInvoiceId
		self.paymentMethodId = source.paymentMethodId
		self.paymentTermsId = source.paymentTermsId
		self.sourceReasonId = source.sourceReasonId
		self.externalContactIds = source.externalContactIds
		self.closeCode = source.closeCode
		self.closeNote = source.closeNote
		self.moduleSource = source.moduleSource
		self.posSource = source.posSource
		self.posPrintCount = source.posPrintCount
		self.totalPaid = source.totalPaid
		self.totalCreditNotes = source.totalCreditNotes
		self.totalDeposits = source.totalDeposits
		self.remainToPay = source.remainToPay
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrInvoice) {
		self.date = source.date
		self.typeCode = source.typeCode
		self.paidCode = source.paidCode
		self.lines = source.lines.map { DolibarrInvoiceLine(copying: $0) }
		self.customerRef = source.customerRef
		self.dueDate = source.dueDate
		self.bankAccountId = source.bankAccountId
		self.sourceInvoiceId = source.sourceInvoiceId
		self.paymentMethodId = source.paymentMethodId
		self.paymentTermsId = source.paymentTermsId
		self.sourceReasonId = source.sourceReasonId
		self.externalContactIds = source.externalContactIds
		self.closeCode = source.closeCode
		self.closeNote = source.closeNote
		self.moduleSource = source.moduleSource
		self.posSource = source.posSource
		self.posPrintCount = source.posPrintCount
		self.totalPaid = source.totalPaid
		self.totalCreditNotes = source.totalCreditNotes
		self.totalDeposits = source.totalDeposits
		self.remainToPay = source.remainToPay
		super.copy(source)
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(date)
		hasher.combine(typeCode)
		hasher.combine(paidCode)
		hasher.combine(lines)
		hasher.combine(optional: customerRef)
		hasher.combine(optional: dueDate)
		hasher.combine(optional: bankAccountId)
		hasher.combine(optional: sourceInvoiceId)
		hasher.combine(optional: paymentMethodId)
		hasher.combine(optional: paymentTermsId)
		hasher.combine(optional: sourceReasonId)
		hasher.combine(optional: externalContactIds)
		hasher.combine(optional: closeCode)
		hasher.combine(optional: closeNote)
		hasher.combine(optional: moduleSource)
		hasher.combine(optional: posSource)
		hasher.combine(optional: posPrintCount)
		hasher.combine(optional: totalPaid)
		hasher.combine(optional: totalCreditNotes)
		hasher.combine(optional: totalDeposits)
		hasher.combine(optional: remainToPay)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrInvoice else { return false }
		return date == other.date
		&& typeCode == other.typeCode
		&& paidCode == other.paidCode
		&& lines == other.lines
		&& customerRef == other.customerRef
		&& dueDate == other.dueDate
		&& bankAccountId == other.bankAccountId
		&& sourceInvoiceId == other.sourceInvoiceId
		&& paymentMethodId == other.paymentMethodId
		&& paymentTermsId == other.paymentTermsId
		&& sourceReasonId == other.sourceReasonId
		&& externalContactIds == other.externalContactIds
		&& closeCode == other.closeCode
		&& closeNote == other.closeNote
		&& moduleSource == other.moduleSource
		&& posSource == other.posSource
		&& posPrintCount == other.posPrintCount
		&& totalPaid == other.totalPaid
		&& totalCreditNotes == other.totalCreditNotes
		&& totalDeposits == other.totalDeposits
		&& remainToPay == other.remainToPay
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotZero(date, forKey: .date)
		try container.encode(typeCode, forKey: .typeCode)
		try container.encode(paidCode, forKey: .paidCode)
		try container.encode(lines, forKey: .lines)
		try container.encodeIfPresent(customerRef, forKey: .customerRef)
		try container.encodeIfPresent(bankAccountId, forKey: .bankAccountId)
		try container.encodeIfPresentAndNotEmpty(sourceInvoiceId, forKey: .sourceInvoiceId)
		try container.encodeIfPresent(paymentMethodId, forKey: .paymentMethodId)
		try container.encodeIfPresent(paymentTermsId, forKey: .paymentTermsId)
		try container.encodeIfPresentAndNotEmpty(sourceReasonId, forKey: .sourceReasonId)
		try container.encodeIfPresent(externalContactIds, forKey: .externalContactIds)
		try container.encodeIfPresent(closeCode, forKey: .closeCode)
		try container.encodeIfPresent(closeNote, forKey: .closeNote)
		try container.encodeIfPresentAndNotEmpty(moduleSource, forKey: .moduleSource)
		try container.encodeIfPresentAndNotEmpty(posSource, forKey: .posSource)
		// Only sent when creating: on update Dolibarr v20+ computes it again from the payment terms, depending on key order
		if id.isEmpty {
			try container.encodeIfPresentAndNotZero(dueDate, forKey: .dueDate)
		}
		try encodeRefExt(to: encoder)
		try encodeLastMainDoc(to: encoder)
		try super.encode(to: encoder)
	}

}
