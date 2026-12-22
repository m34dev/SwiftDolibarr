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
//  DolibarrSupplierInvoice.swift
//  SwiftDolibarr
//
//  Created by William Mead on 15/09/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr supplier invoice object.
///
/// Maps to the Dolibarr `/supplierinvoices` REST API endpoint. Inherits common commercial
/// transaction properties such as third-party ID and totals from
/// ``CommonCommercialTransactionObject``.
///
/// ## Overview
///
/// Each supplier invoice has a ``type`` (standard, replacement, credit note, deposit),
/// a ``status``, and an array of ``DolibarrSupplierInvoiceLine`` items. The ``close``
/// property provides the reason when a supplier invoice has been closed. The inherited
/// ``thirdPartyId`` represents the **supplier's** third-party ID.
///
/// ## Writing supplier invoices
///
/// The encoded body is used to create and modify a supplier invoice:
/// - `POST /supplierinvoices` requires ``thirdPartyId`` (`socid`). Dolibarr sets the date to now when ``date``
///   is `0` (not sent), gives the invoice a provisional `(PROVn)` reference, and adds the ``lines`` if any.
///   ``bankAccountId``, the incoterms and ``multicurrencyRate`` are only saved on creation.
/// - `PUT /supplierinvoices/{id}` overwrites the fields sent, totals included, and keeps the others.
///   Send a supplier invoice fetched after its last line change, so that its totals are up to date.
///   ``pdfModel`` is only saved on update.
/// - `DELETE /supplierinvoices/{id}` has no body.
///
/// The status is never encoded: it changes through the `validate`, `settodraft`, `settopaid`
/// and `settounpaid` routes. Lines are added, modified and deleted through the line routes,
/// see ``DolibarrSupplierInvoiceLine``. Dolibarr computes the local tax and multicurrency totals,
/// and fills in the payment codes and the incoterms label from their IDs: these read-only fields are never encoded.
///
/// Dates are Unix timestamps: `0`, `""` and `null` decode as `nil`, except ``date``, which decodes as `0`.
///
/// - Note: Requires the **Supplier invoice (Facture fournisseur)** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrSupplierInvoiceLine``
/// - SeeAlso: ``DolibarrInvoiceType``
/// - SeeAlso: ``DolibarrSupplierInvoiceClose``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrSupplierInvoice: CommonCommercialTransactionObject {

	// MARK: - Properties

	// Required

	/// Supplier invoice date (Unix timestamp)
	public var date: Int

	/// Supplier invoice type code
	///
	/// - Mapped Dolibarr property: **type**
	public var typeCode: String

	/// Supplier invoice paid code
	///
	/// - Mapped Dolibarr property: **paye**
	public var paidCode: String

	/// Supplier invoice lines
	public var lines: [DolibarrSupplierInvoiceLine]

	// Optional

	/// Supplier's own reference for this invoice
	///
	/// - Mapped Dolibarr property: **ref_supplier**
	public var supplierRef: String?

	/// Supplier invoice label
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String?

	/// Default bank account ID used to pay the supplier invoice, only saved on creation
	///
	/// - Mapped Dolibarr property: **fk_account**
	public var bankAccountId: String?

	/// Source invoice ID of a replacement invoice or a credit note
	///
	/// - Mapped Dolibarr property: **fk_facture_source**
	public var sourceInvoiceId: String?

	/// Supplier invoice creation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **datec**
	public var dateCreation: Int?

	/// Supplier invoice validation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_validation**
	public var dateValidation: Int?

	/// Supplier invoice payment due date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_echeance**
	public var dueDate: Int?

	/// Supplier invoice last generated main document path
	///
	/// - Mapped Dolibarr property: **last_main_doc**
	public var lastMainDoc: String?

	/// Supplier invoice author user ID
	///
	/// - Mapped Dolibarr property: **user_creation_id**
	public var userAuthorId: String?

	/// Supplier invoice payment method ID
	///
	/// - Mapped Dolibarr property: **mode_reglement_id**
	public var paymentMethodId: String?

	/// Supplier invoice payment terms ID
	///
	/// - Mapped Dolibarr property: **cond_reglement_id**
	public var paymentTermsId: String?

	/// Supplier invoice close code
	///
	/// - Mapped Dolibarr property: **close_code**
	public var closeCode: String?

	/// Supplier invoice close note
	///
	/// - Mapped Dolibarr property: **close_note**
	public var closeNote: String?

	/// Supplier invoice external reference, set by an external system
	///
	/// - Mapped Dolibarr property: **ref_ext**
	public var refExt: String?

	/// Supplier invoice PDF model name, only saved on update
	///
	/// - Mapped Dolibarr property: **model_pdf**
	public var pdfModel: String?

	/// Whether VAT reverse charge applies to the supplier invoice, `1` when it does
	///
	/// - Mapped Dolibarr property: **vat_reverse_charge**
	public var vatReverseCharge: String?

	/// Incoterms ID, with the **Incoterms** module, only saved on creation
	///
	/// - Mapped Dolibarr property: **fk_incoterms**
	public var incotermsId: String?

	/// Incoterms location, with the **Incoterms** module, only saved on creation
	///
	/// - Mapped Dolibarr property: **location_incoterms**
	public var incotermsLocation: String?

	/// Supplier invoice multicurrency exchange rate, with the **Multicurrency** module
	///
	/// - Mapped Dolibarr property: **multicurrency_tx**
	///
	/// - Note: Only saved on creation, along with ``multicurrencyCode``: `PUT /supplierinvoices/{id}` ignores it.
	///   Dolibarr uses the currency's current rate when it is not sent.
	public var multicurrencyRate: String?

	// Read-only

	/// Supplier invoice payment method code
	///
	/// - Mapped Dolibarr property: **mode_reglement_code**
	///
	/// - Note: Read-only, never encoded. Filled in by Dolibarr from ``paymentMethodId``.
	public var paymentMethodCode: String?

	/// Supplier invoice payment terms code
	///
	/// - Mapped Dolibarr property: **cond_reglement_code**
	///
	/// - Note: Read-only, never encoded. Filled in by Dolibarr from ``paymentTermsId``.
	public var paymentTermsCode: String?

	/// Incoterms label, with the **Incoterms** module
	///
	/// - Mapped Dolibarr property: **label_incoterms**
	///
	/// - Note: Read-only, never encoded.
	public var incotermsLabel: String?

	/// Supplier invoice total of local tax 1
	///
	/// - Mapped Dolibarr property: **total_localtax1**
	///
	/// - Note: Read-only, never encoded. Computed by Dolibarr from the lines.
	public var totalLocalTax1: String?

	/// Supplier invoice total of local tax 2
	///
	/// - Mapped Dolibarr property: **total_localtax2**
	///
	/// - Note: Read-only, never encoded. Computed by Dolibarr from the lines.
	public var totalLocalTax2: String?

	/// Supplier invoice total amount excluding tax, in the invoice currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ht**
	///
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalExclTax: String?

	/// Supplier invoice total tax amount, in the invoice currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_tva**
	///
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalTax: String?

	/// Supplier invoice total amount including tax, in the invoice currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ttc**
	///
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalInclTax: String?

	// Computed

	/// ID of the user who created the supplier invoice
	override public var createdByUserId: String? {
		super.createdByUserId ?? Self.userId(userAuthorId)
	}

	/// Supplier invoice date
	public var dateInvoiced: Date {
		Date(timeIntervalSince1970: TimeInterval(date))
	}

	/// Supplier invoice creation date
	override public var dateCreated: Date? {
		Self.date(from: dateCreation) ?? super.dateCreated
	}

	/// Supplier invoice validation date
	override public var dateValidated: Date? {
		Self.date(from: dateValidation) ?? super.dateValidated
	}

	/// Supplier invoice due date
	public var dateDue: Date? {
		guard let dueDate else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dueDate))
	}

	/// Whether VAT reverse charge applies to the supplier invoice
	public var isVatReverseCharge: Bool {
		vatReverseCharge == "1"
	}

	/// Supplier invoice total of local tax 1 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax1Value: Double? {
		totalLocalTax1.flatMap(Double.init)
	}

	/// Supplier invoice total of local tax 2 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax2Value: Double? {
		totalLocalTax2.flatMap(Double.init)
	}

	/// Supplier invoice multicurrency exchange rate as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyRateValue: Double? {
		multicurrencyRate.flatMap(Double.init)
	}

	/// Supplier invoice total amount excluding tax in the invoice currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalExclTaxValue: Double? {
		multicurrencyTotalExclTax.flatMap(Double.init)
	}

	/// Supplier invoice total tax amount in the invoice currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalTaxValue: Double? {
		multicurrencyTotalTax.flatMap(Double.init)
	}

	/// Supplier invoice total amount including tax in the invoice currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalInclTaxValue: Double? {
		multicurrencyTotalInclTax.flatMap(Double.init)
	}

	/// Associated supplier invoice status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.supplierInvoices.first(where: { $0.code == statusCode }) else { return .unknown }
		return status
	}

	/// Associated supplier invoice type
	public var type: DolibarrInvoiceType {
		guard let type = DolibarrInvoiceType.allTypes.first(where: { $0.code == typeCode }) else { return .unknown }
		return type
	}

	/// Associated supplier invoice close reason
	public var close: DolibarrSupplierInvoiceClose? {
		guard let close = DolibarrSupplierInvoiceClose.allClose.first(where: { $0.code == closeCode }) else { return .unknown }
		return close
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case lines
		case supplierRef = "ref_supplier"
		case label
		case bankAccountId = "fk_account"
		case sourceInvoiceId = "fk_facture_source"
		case userAuthorId = "user_creation_id"
		case date
		case dateCreation = "datec"
		case dateValidation = "date_validation"
		case dueDate = "date_echeance"
		case lastMainDoc = "last_main_doc"
		case paymentMethodId = "mode_reglement_id"
		case paymentTermsId = "cond_reglement_id"
		case typeCode = "type"
		case paidCode = "paye"
		case closeCode = "close_code"
		case closeNote = "close_note"
		case refExt = "ref_ext"
		case pdfModel = "model_pdf"
		case vatReverseCharge = "vat_reverse_charge"
		case incotermsId = "fk_incoterms"
		case incotermsLocation = "location_incoterms"
		case multicurrencyRate = "multicurrency_tx"
		case paymentMethodCode = "mode_reglement_code"
		case paymentTermsCode = "cond_reglement_code"
		case incotermsLabel = "label_incoterms"
		case totalLocalTax1 = "total_localtax1"
		case totalLocalTax2 = "total_localtax2"
		case multicurrencyTotalExclTax = "multicurrency_total_ht"
		case multicurrencyTotalTax = "multicurrency_total_tva"
		case multicurrencyTotalInclTax = "multicurrency_total_ttc"
	}

	// MARK: - Inits

	public init(
		date: Int = 0,
		typeCode: String = "0",
		paidCode: String = "0",
		lines: [DolibarrSupplierInvoiceLine] = [],
		supplierRef: String? = nil,
		label: String? = nil,
		bankAccountId: String? = nil,
		sourceInvoiceId: String? = nil,
		dateCreation: Int? = nil,
		dateValidation: Int? = nil,
		dueDate: Int? = nil,
		lastMainDoc: String? = nil,
		userAuthorId: String? = nil,
		paymentMethodId: String? = nil,
		paymentTermsId: String? = nil,
		closeCode: String? = nil,
		closeNote: String? = nil,
		refExt: String? = nil,
		pdfModel: String? = nil,
		vatReverseCharge: String? = nil,
		incotermsId: String? = nil,
		incotermsLocation: String? = nil,
		multicurrencyRate: String? = nil,
		paymentMethodCode: String? = nil,
		paymentTermsCode: String? = nil,
		incotermsLabel: String? = nil,
		totalLocalTax1: String? = nil,
		totalLocalTax2: String? = nil,
		multicurrencyTotalExclTax: String? = nil,
		multicurrencyTotalTax: String? = nil,
		multicurrencyTotalInclTax: String? = nil,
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
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil
	) {
		self.date = date
		self.typeCode = typeCode
		self.paidCode = paidCode
		self.lines = lines
		self.supplierRef = supplierRef
		self.label = label
		self.bankAccountId = bankAccountId
		self.sourceInvoiceId = sourceInvoiceId
		self.dateCreation = dateCreation
		self.dateValidation = dateValidation
		self.dueDate = dueDate
		self.lastMainDoc = lastMainDoc
		self.userAuthorId = userAuthorId
		self.paymentMethodId = paymentMethodId
		self.paymentTermsId = paymentTermsId
		self.closeCode = closeCode
		self.closeNote = closeNote
		self.refExt = refExt
		self.pdfModel = pdfModel
		self.vatReverseCharge = vatReverseCharge
		self.incotermsId = incotermsId
		self.incotermsLocation = incotermsLocation
		self.multicurrencyRate = multicurrencyRate
		self.paymentMethodCode = paymentMethodCode
		self.paymentTermsCode = paymentTermsCode
		self.incotermsLabel = incotermsLabel
		self.totalLocalTax1 = totalLocalTax1
		self.totalLocalTax2 = totalLocalTax2
		self.multicurrencyTotalExclTax = multicurrencyTotalExclTax
		self.multicurrencyTotalTax = multicurrencyTotalTax
		self.multicurrencyTotalInclTax = multicurrencyTotalInclTax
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
			self.date = try container.decodeTimestampIfPresent(forKey: .date) ?? 0
			self.typeCode = try container.decode(MultiType.self, forKey: .typeCode).stringValue
			self.paidCode = try container.decode(MultiType.self, forKey: .paidCode).stringValue
			self.lines = try container.decode([DolibarrSupplierInvoiceLine].self, forKey: .lines)
			self.supplierRef = try container.decodeIfPresent(String.self, forKey: .supplierRef)
			self.label = try container.decodeIfPresent(String.self, forKey: .label)
			self.bankAccountId = try container.decodeIdIfPresent(forKey: .bankAccountId)
			self.sourceInvoiceId = try container.decodeIdIfPresent(forKey: .sourceInvoiceId)
			self.dateCreation = try container.decodeTimestampIfPresent(forKey: .dateCreation)
			self.dateValidation = try container.decodeTimestampIfPresent(forKey: .dateValidation)
			self.dueDate = try container.decodeTimestampIfPresent(forKey: .dueDate)
			self.lastMainDoc = try container.decodeIfPresent(String.self, forKey: .lastMainDoc)
			self.userAuthorId = try container.decodeIfPresent(String.self, forKey: .userAuthorId)
			self.paymentMethodId = try container.decodeIfPresent(String.self, forKey: .paymentMethodId)
			self.paymentTermsId = try container.decodeIfPresent(String.self, forKey: .paymentTermsId)
			self.closeCode = try container.decodeIfPresent(String.self, forKey: .closeCode)
			self.closeNote = try container.decodeIfPresent(String.self, forKey: .closeNote)
			self.refExt = try container.decodeNonEmptyStringIfPresent(forKey: .refExt)
			self.pdfModel = try container.decodeIfPresent(String.self, forKey: .pdfModel)
			self.vatReverseCharge = try container.decodeNonEmptyStringIfPresent(forKey: .vatReverseCharge)
			self.incotermsId = try container.decodeIdIfPresent(forKey: .incotermsId)
			self.incotermsLocation = try container.decodeNonEmptyStringIfPresent(forKey: .incotermsLocation)
			self.multicurrencyRate = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyRate)
			self.paymentMethodCode = try container.decodeNonEmptyStringIfPresent(forKey: .paymentMethodCode)
			self.paymentTermsCode = try container.decodeNonEmptyStringIfPresent(forKey: .paymentTermsCode)
			self.incotermsLabel = try container.decodeNonEmptyStringIfPresent(forKey: .incotermsLabel)
			self.totalLocalTax1 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax1)
			self.totalLocalTax2 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax2)
			self.multicurrencyTotalExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalExclTax)
			self.multicurrencyTotalTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalTax)
			self.multicurrencyTotalInclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalInclTax)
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

    public init(copying source: DolibarrSupplierInvoice) {
        self.date = source.date
        self.typeCode = source.typeCode
        self.paidCode = source.paidCode
        self.lines = source.lines
        self.supplierRef = source.supplierRef
        self.label = source.label
        self.bankAccountId = source.bankAccountId
        self.sourceInvoiceId = source.sourceInvoiceId
        self.dateCreation = source.dateCreation
        self.dateValidation = source.dateValidation
        self.dueDate = source.dueDate
        self.lastMainDoc = source.lastMainDoc
        self.userAuthorId = source.userAuthorId
        self.paymentMethodId = source.paymentMethodId
        self.paymentTermsId = source.paymentTermsId
        self.closeCode = source.closeCode
        self.closeNote = source.closeNote
        self.refExt = source.refExt
        self.pdfModel = source.pdfModel
        self.vatReverseCharge = source.vatReverseCharge
        self.incotermsId = source.incotermsId
        self.incotermsLocation = source.incotermsLocation
        self.multicurrencyRate = source.multicurrencyRate
        self.paymentMethodCode = source.paymentMethodCode
        self.paymentTermsCode = source.paymentTermsCode
        self.incotermsLabel = source.incotermsLabel
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrSupplierInvoice) {
        self.date = source.date
        self.typeCode = source.typeCode
        self.paidCode = source.paidCode
        self.lines = source.lines
        self.supplierRef = source.supplierRef
        self.label = source.label
        self.bankAccountId = source.bankAccountId
        self.sourceInvoiceId = source.sourceInvoiceId
        self.dateCreation = source.dateCreation
        self.dateValidation = source.dateValidation
        self.dueDate = source.dueDate
        self.lastMainDoc = source.lastMainDoc
        self.userAuthorId = source.userAuthorId
        self.paymentMethodId = source.paymentMethodId
        self.paymentTermsId = source.paymentTermsId
        self.closeCode = source.closeCode
        self.closeNote = source.closeNote
        self.refExt = source.refExt
        self.pdfModel = source.pdfModel
        self.vatReverseCharge = source.vatReverseCharge
        self.incotermsId = source.incotermsId
        self.incotermsLocation = source.incotermsLocation
        self.multicurrencyRate = source.multicurrencyRate
        self.paymentMethodCode = source.paymentMethodCode
        self.paymentTermsCode = source.paymentTermsCode
        self.incotermsLabel = source.incotermsLabel
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(date)
		hasher.combine(typeCode)
		hasher.combine(paidCode)
		hasher.combine(lines)
		hasher.combine(optional: supplierRef)
		hasher.combine(optional: label)
		hasher.combine(optional: bankAccountId)
		hasher.combine(optional: sourceInvoiceId)
		hasher.combine(optional: dateCreation)
		hasher.combine(optional: dateValidation)
		hasher.combine(optional: dueDate)
		hasher.combine(optional: lastMainDoc)
		hasher.combine(optional: userAuthorId)
		hasher.combine(optional: paymentMethodId)
		hasher.combine(optional: paymentTermsId)
		hasher.combine(optional: closeCode)
		hasher.combine(optional: closeNote)
		hasher.combine(optional: refExt)
		hasher.combine(optional: pdfModel)
		hasher.combine(optional: vatReverseCharge)
		hasher.combine(optional: incotermsId)
		hasher.combine(optional: incotermsLocation)
		hasher.combine(optional: multicurrencyRate)
		hasher.combine(optional: paymentMethodCode)
		hasher.combine(optional: paymentTermsCode)
		hasher.combine(optional: incotermsLabel)
		hasher.combine(optional: totalLocalTax1)
		hasher.combine(optional: totalLocalTax2)
		hasher.combine(optional: multicurrencyTotalExclTax)
		hasher.combine(optional: multicurrencyTotalTax)
		hasher.combine(optional: multicurrencyTotalInclTax)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrSupplierInvoice else { return false }
		return date == other.date
		&& typeCode == other.typeCode
		&& paidCode == other.paidCode
		&& lines == other.lines
		&& supplierRef == other.supplierRef
		&& label == other.label
		&& bankAccountId == other.bankAccountId
		&& sourceInvoiceId == other.sourceInvoiceId
		&& dateCreation == other.dateCreation
		&& dateValidation == other.dateValidation
		&& dueDate == other.dueDate
		&& lastMainDoc == other.lastMainDoc
		&& userAuthorId == other.userAuthorId
		&& paymentMethodId == other.paymentMethodId
		&& paymentTermsId == other.paymentTermsId
		&& closeCode == other.closeCode
		&& closeNote == other.closeNote
		&& refExt == other.refExt
		&& pdfModel == other.pdfModel
		&& vatReverseCharge == other.vatReverseCharge
		&& incotermsId == other.incotermsId
		&& incotermsLocation == other.incotermsLocation
		&& multicurrencyRate == other.multicurrencyRate
		&& paymentMethodCode == other.paymentMethodCode
		&& paymentTermsCode == other.paymentTermsCode
		&& incotermsLabel == other.incotermsLabel
		&& totalLocalTax1 == other.totalLocalTax1
		&& totalLocalTax2 == other.totalLocalTax2
		&& multicurrencyTotalExclTax == other.multicurrencyTotalExclTax
		&& multicurrencyTotalTax == other.multicurrencyTotalTax
		&& multicurrencyTotalInclTax == other.multicurrencyTotalInclTax
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotZero(date, forKey: .date)
		try container.encode(typeCode, forKey: .typeCode)
		try container.encode(paidCode, forKey: .paidCode)
		try container.encode(lines, forKey: .lines)
		try container.encodeIfPresent(supplierRef, forKey: .supplierRef)
		try container.encodeIfPresent(label, forKey: .label)
		try container.encodeIfPresent(bankAccountId, forKey: .bankAccountId)
		try container.encodeIfPresent(sourceInvoiceId, forKey: .sourceInvoiceId)
		try container.encodeIfPresentAndNotZero(dateCreation, forKey: .dateCreation)
		try container.encodeIfPresentAndNotZero(dateValidation, forKey: .dateValidation)
		try container.encodeIfPresentAndNotZero(dueDate, forKey: .dueDate)
		try container.encodeIfPresent(lastMainDoc, forKey: .lastMainDoc)
		try container.encodeIfPresent(userAuthorId, forKey: .userAuthorId)
		try container.encodeIfPresent(paymentMethodId, forKey: .paymentMethodId)
		try container.encodeIfPresent(paymentTermsId, forKey: .paymentTermsId)
		try container.encodeIfPresent(closeCode, forKey: .closeCode)
		try container.encodeIfPresent(closeNote, forKey: .closeNote)
		try container.encodeIfPresentAndNotEmpty(refExt, forKey: .refExt)
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		try container.encodeIfPresentAndNotEmpty(vatReverseCharge, forKey: .vatReverseCharge)
		try container.encodeIfPresentAndNotEmpty(incotermsId, forKey: .incotermsId)
		try container.encodeIfPresentAndNotEmpty(incotermsLocation, forKey: .incotermsLocation)
		try container.encodeIfPresentAndNotEmpty(multicurrencyRate, forKey: .multicurrencyRate)
		try super.encode(to: encoder)
	}

}
