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
//  DolibarrBankAccountLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A transaction line of a Dolibarr bank or cash account, the Dolibarr `AccountLine` object.
///
/// Routes, all under `/bankaccounts`:
/// - `GET {id}/lines`: every line of the account, ordered by ID. There is no limit, page or sort:
///   narrow the list with `sqlfilters` on the `llx_bank` columns, e.g. `(t.dateo:>=:'2026-01-01')`;
/// - `GET lines/{line_id}` (v23+): one line;
/// - `POST {id}/lines`: adds a line, encoded by ``encode(to:)``, and returns its ID;
/// - `PUT {id}/lines/{line_id}` (v20+): updates the line, but Dolibarr only reads ``label`` from the same body;
/// - `DELETE {id}/lines/{line_id}` (v20+): deletes the line.
///
/// Payments create their own line: see ``DolibarrPayment/bankLineId``. Links from a line to the payment,
/// third party or transfer it records are listed with ``DolibarrBankAccountLineLink``.
///
/// Labels of lines created by Dolibarr are often a translation key in parentheses, e.g. `(CustomerInvoicePayment)`.
///
/// - Note: Requires the **Banque** module to be activated in Dolibarr. Reading needs the `banque` `lire` right,
///   adding, updating and deleting the `banque` `modifier` right.
///   A cash account (``DolibarrBankAccount/isCash``) only accepts lines of type `LIQ`.
/// - SeeAlso: ``DolibarrBankAccount``
/// - SeeAlso: ``DolibarrPaymentMethod``
/// - SeeAlso: ``DolibarrUserPermissionsBank``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrBankAccountLine: Hashable, Codable, DolibarrObject {

	// MARK: - Properties

	/// Line ID
	///
	/// - Mapped Dolibarr property: **id**
	public var id: String

	/// Reference, the line ID, read-only
	///
	/// - Mapped Dolibarr property: **ref**
	public var ref: String

	/// Bank account ID, which is part of the add, update and delete routes, not of the body
	///
	/// - Mapped Dolibarr property: **fk_account**
	public var accountId: String

	/// Operation date (Unix timestamp), required to add a line
	///
	/// - Mapped Dolibarr property: **dateo**, **date** when written
	public var dateTimestamp: Int?

	/// Value date (Unix timestamp): Dolibarr uses the operation date when unset
	///
	/// - Mapped Dolibarr property: **datev**
	public var valueDateTimestamp: Int?

	/// Payment type code, a ``DolibarrPaymentMethod/code`` such as `VIR`, `CHQ`, `CB` or `LIQ`, required to add a line
	///
	/// Dolibarr also uses `SOLD` for the initial balance.
	///
	/// - Mapped Dolibarr property: **fk_type**, **type** when written
	public var typeCode: String?

	/// Label, required to add a line
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String

	/// Amount in the account currency: positive for money in, negative for money out
	///
	/// - Mapped Dolibarr property: **amount**
	public var amount: String

	/// Cheque or transfer number
	///
	/// - Mapped Dolibarr property: **num_chq**, **cheque_number** when written
	public var chequeNumber: String?

	/// Cheque issuer name
	///
	/// - Mapped Dolibarr property: **emetteur**, **cheque_writer** when written
	public var chequeIssuer: String?

	/// Cheque issuer bank name
	///
	/// - Mapped Dolibarr property: **bank_chq**, **cheque_bank** when written
	public var chequeBank: String?

	/// Bank statement number, set when the line is reconciled
	///
	/// - Mapped Dolibarr property: **num_releve**
	public var statementNumber: String?

	/// Accounting account code, write only: `GET` routes don't return it
	///
	/// Dolibarr's web interface asks for it on free entries when the accountancy module is on.
	///
	/// - Mapped Dolibarr property: **numero_compte**, **accountancycode** when written
	public var accountingCode: String?

	/// Bank line category ID, write only
	///
	/// - Mapped Dolibarr property: **category**
	public var categoryId: String?

	/// Creation date (Unix timestamp), read-only
	///
	/// - Mapped Dolibarr property: **datec**
	public var dateCreationTimestamp: Int?

	/// Amount in the main company currency, when the account uses another currency, read-only
	///
	/// - Mapped Dolibarr property: **amount_main_currency**
	public var amountMainCurrency: String?

	/// Note, read-only
	///
	/// - Mapped Dolibarr property: **note**
	public var note: String?

	/// Bank account reference, read-only
	///
	/// - Mapped Dolibarr property: **bank_account_ref**
	public var accountRef: String?

	/// Bank account label, read-only
	///
	/// - Mapped Dolibarr property: **bank_account_label**
	public var accountLabel: String?

	/// Whether the line is reconciled with a bank statement, read-only
	///
	/// - Mapped Dolibarr property: **rappro**
	public var isReconciled: Bool

	/// Cheque deposit receipt ID, read-only
	///
	/// - Mapped Dolibarr property: **fk_bordereau**
	public var chequeReceiptId: String?

	/// ID of the user who created the line, read-only
	///
	/// - Mapped Dolibarr property: **fk_user_author**
	public var userAuthorId: String?

	/// ID of the user who reconciled the line, read-only
	///
	/// - Mapped Dolibarr property: **fk_user_rappro**
	public var userReconciledId: String?

	// MARK: - Computed properties

	/// Operation date
	public var date: Date? {
		get {
			guard let dateTimestamp else { return nil }
			return Date(timeIntervalSince1970: TimeInterval(dateTimestamp))
		}
		set {
			dateTimestamp = newValue.map { Int($0.timeIntervalSince1970) }
		}
	}

	/// Value date
	public var valueDate: Date? {
		get {
			guard let valueDateTimestamp else { return nil }
			return Date(timeIntervalSince1970: TimeInterval(valueDateTimestamp))
		}
		set {
			valueDateTimestamp = newValue.map { Int($0.timeIntervalSince1970) }
		}
	}

	/// Creation date
	public var dateCreation: Date? {
		dateCreationTimestamp.map { Date(timeIntervalSince1970: TimeInterval($0)) }
	}

	/// Amount as a number
	public var amountValue: Double {
		Double(amount) ?? 0
	}

	/// Amount in the main company currency as a number
	public var amountMainCurrencyValue: Double? {
		amountMainCurrency.flatMap(Double.init)
	}

	/// Whether the line brings money in
	public var isCredit: Bool {
		amountValue > 0
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case id
		case ref
		case accountId = "fk_account"
		case dateTimestamp = "dateo"
		case valueDateTimestamp = "datev"
		case typeCode = "fk_type"
		case label
		case amount
		case chequeNumber = "num_chq"
		case chequeIssuer = "emetteur"
		case chequeBank = "bank_chq"
		case statementNumber = "num_releve"
		case accountingCode = "numero_compte"
		case dateCreationTimestamp = "datec"
		case amountMainCurrency = "amount_main_currency"
		case note
		case accountRef = "bank_account_ref"
		case accountLabel = "bank_account_label"
		case isReconciled = "rappro"
		case chequeReceiptId = "fk_bordereau"
		case userAuthorId = "fk_user_author"
		case userReconciledId = "fk_user_rappro"
	}

	/// Keys of the `POST /bankaccounts/{id}/lines` body
	enum WriteCodingKeys: String, CodingKey {
		case date
		case type
		case label
		case amount
		case category
		case chequeNumber = "cheque_number"
		case chequeWriter = "cheque_writer"
		case chequeBank = "cheque_bank"
		case accountancyCode = "accountancycode"
		case valueDate = "datev"
		case statementNumber = "num_releve"
	}

	// MARK: - Inits

	public init(
		id: String = "",
		ref: String = "",
		accountId: String = "",
		dateTimestamp: Int? = nil,
		valueDateTimestamp: Int? = nil,
		typeCode: String? = nil,
		label: String = "",
		amount: String = "",
		chequeNumber: String? = nil,
		chequeIssuer: String? = nil,
		chequeBank: String? = nil,
		statementNumber: String? = nil,
		accountingCode: String? = nil,
		categoryId: String? = nil,
		dateCreationTimestamp: Int? = nil,
		amountMainCurrency: String? = nil,
		note: String? = nil,
		accountRef: String? = nil,
		accountLabel: String? = nil,
		isReconciled: Bool = false,
		chequeReceiptId: String? = nil,
		userAuthorId: String? = nil,
		userReconciledId: String? = nil
	) {
		self.id = id
		self.ref = ref
		self.accountId = accountId
		self.dateTimestamp = dateTimestamp
		self.valueDateTimestamp = valueDateTimestamp
		self.typeCode = typeCode
		self.label = label
		self.amount = amount
		self.chequeNumber = chequeNumber
		self.chequeIssuer = chequeIssuer
		self.chequeBank = chequeBank
		self.statementNumber = statementNumber
		self.accountingCode = accountingCode
		self.categoryId = categoryId
		self.dateCreationTimestamp = dateCreationTimestamp
		self.amountMainCurrency = amountMainCurrency
		self.note = note
		self.accountRef = accountRef
		self.accountLabel = accountLabel
		self.isReconciled = isReconciled
		self.chequeReceiptId = chequeReceiptId
		self.userAuthorId = userAuthorId
		self.userReconciledId = userReconciledId
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			func string(_ key: CodingKeys) throws -> String? {
				guard let value = try container.decodeIfPresent(MultiType.self, forKey: key)?.stringValue, !value.isEmpty else {
					return nil
				}
				return value
			}
			let id = try container.decode(MultiType.self, forKey: .id).stringValue
			self.id = id
			self.ref = try string(.ref) ?? id
			self.accountId = try container.decodeIdIfPresent(forKey: .accountId) ?? ""
			self.dateTimestamp = try container.decodeTimestampIfPresent(forKey: .dateTimestamp)
			self.valueDateTimestamp = try container.decodeTimestampIfPresent(forKey: .valueDateTimestamp)
			self.typeCode = try string(.typeCode)
			self.label = try string(.label) ?? ""
			self.amount = try string(.amount) ?? ""
			self.chequeNumber = try string(.chequeNumber)
			self.chequeIssuer = try string(.chequeIssuer)
			self.chequeBank = try string(.chequeBank)
			self.statementNumber = try string(.statementNumber)
			self.accountingCode = try string(.accountingCode)
			self.categoryId = nil
			self.dateCreationTimestamp = try container.decodeTimestampIfPresent(forKey: .dateCreationTimestamp)
			self.amountMainCurrency = try string(.amountMainCurrency)
			self.note = try string(.note)
			self.accountRef = try string(.accountRef)
			self.accountLabel = try string(.accountLabel)
			self.isReconciled = try container.decodeIfPresent(MultiType.self, forKey: .isReconciled)?.intValue == 1
			self.chequeReceiptId = try container.decodeIdIfPresent(forKey: .chequeReceiptId)
			self.userAuthorId = try container.decodeIdIfPresent(forKey: .userAuthorId)
			self.userReconciledId = try container.decodeIdIfPresent(forKey: .userReconciledId)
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

	public convenience init(copying source: DolibarrBankAccountLine) {
		self.init()
		copy(source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrBankAccountLine) {
		self.id = source.id
		self.ref = source.ref
		self.accountId = source.accountId
		self.dateTimestamp = source.dateTimestamp
		self.valueDateTimestamp = source.valueDateTimestamp
		self.typeCode = source.typeCode
		self.label = source.label
		self.amount = source.amount
		self.chequeNumber = source.chequeNumber
		self.chequeIssuer = source.chequeIssuer
		self.chequeBank = source.chequeBank
		self.statementNumber = source.statementNumber
		self.accountingCode = source.accountingCode
		self.categoryId = source.categoryId
		self.dateCreationTimestamp = source.dateCreationTimestamp
		self.amountMainCurrency = source.amountMainCurrency
		self.note = source.note
		self.accountRef = source.accountRef
		self.accountLabel = source.accountLabel
		self.isReconciled = source.isReconciled
		self.chequeReceiptId = source.chequeReceiptId
		self.userAuthorId = source.userAuthorId
		self.userReconciledId = source.userReconciledId
	}

	// MARK: - Protocol methods

	public func hash(into hasher: inout Hasher) {
		hasher.combine(id)
		hasher.combine(ref)
		hasher.combine(accountId)
		hasher.combine(dateTimestamp)
		hasher.combine(valueDateTimestamp)
		hasher.combine(typeCode)
		hasher.combine(label)
		hasher.combine(amount)
		hasher.combine(chequeNumber)
		hasher.combine(chequeIssuer)
		hasher.combine(chequeBank)
		hasher.combine(statementNumber)
		hasher.combine(accountingCode)
		hasher.combine(categoryId)
		hasher.combine(dateCreationTimestamp)
		hasher.combine(amountMainCurrency)
		hasher.combine(note)
		hasher.combine(accountRef)
		hasher.combine(accountLabel)
		hasher.combine(isReconciled)
		hasher.combine(chequeReceiptId)
		hasher.combine(userAuthorId)
		hasher.combine(userReconciledId)
	}

	/// Encodes the `POST /bankaccounts/{id}/lines` body
	///
	/// - Throws: `EncodingError.invalidValue` when ``dateTimestamp``, ``typeCode`` or ``label`` is missing,
	///   or ``amount`` is not a number. Zero and negative amounts are allowed.
	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: WriteCodingKeys.self)
		func invalid(_ key: WriteCodingKeys, _ description: String) -> EncodingError {
			EncodingError.invalidValue(self, EncodingError.Context(codingPath: encoder.codingPath + [key], debugDescription: description))
		}
		guard let dateTimestamp, dateTimestamp > 0 else {
			throw invalid(.date, "Bank line date is required")
		}
		guard let typeCode = typeCode?.trimmingCharacters(in: .whitespaces), !typeCode.isEmpty else {
			throw invalid(.type, "Bank line payment type code is required")
		}
		let label = label.trimmingCharacters(in: .whitespacesAndNewlines)
		guard !label.isEmpty else {
			throw invalid(.label, "Bank line label is required")
		}
		let amountText = amount.trimmingCharacters(in: .whitespaces)
		guard let amountValue = Decimal(string: amountText, locale: Locale(identifier: "en_US_POSIX")), amountValue.isFinite else {
			throw invalid(.amount, "Bank line amount must be a number")
		}
		try container.encode(dateTimestamp, forKey: .date)
		try container.encode(typeCode, forKey: .type)
		try container.encode(label, forKey: .label)
		try container.encode(amountValue, forKey: .amount)
		if let categoryId, let categoryIdValue = Int(categoryId), categoryIdValue > 0 {
			try container.encode(categoryIdValue, forKey: .category)
		}
		try container.encodeIfPresentAndNotEmpty(chequeNumber, forKey: .chequeNumber)
		try container.encodeIfPresentAndNotEmpty(chequeIssuer, forKey: .chequeWriter)
		try container.encodeIfPresentAndNotEmpty(chequeBank, forKey: .chequeBank)
		try container.encodeIfPresentAndNotEmpty(accountingCode, forKey: .accountancyCode)
		try container.encodeIfPresentAndNotZero(valueDateTimestamp, forKey: .valueDate)
		try container.encodeIfPresentAndNotEmpty(statementNumber, forKey: .statementNumber)
	}

	public static func == (lhs: DolibarrBankAccountLine, rhs: DolibarrBankAccountLine) -> Bool {
		lhs.id == rhs.id
		&& lhs.ref == rhs.ref
		&& lhs.accountId == rhs.accountId
		&& lhs.dateTimestamp == rhs.dateTimestamp
		&& lhs.valueDateTimestamp == rhs.valueDateTimestamp
		&& lhs.typeCode == rhs.typeCode
		&& lhs.label == rhs.label
		&& lhs.amount == rhs.amount
		&& lhs.chequeNumber == rhs.chequeNumber
		&& lhs.chequeIssuer == rhs.chequeIssuer
		&& lhs.chequeBank == rhs.chequeBank
		&& lhs.statementNumber == rhs.statementNumber
		&& lhs.accountingCode == rhs.accountingCode
		&& lhs.categoryId == rhs.categoryId
		&& lhs.dateCreationTimestamp == rhs.dateCreationTimestamp
		&& lhs.amountMainCurrency == rhs.amountMainCurrency
		&& lhs.note == rhs.note
		&& lhs.accountRef == rhs.accountRef
		&& lhs.accountLabel == rhs.accountLabel
		&& lhs.isReconciled == rhs.isReconciled
		&& lhs.chequeReceiptId == rhs.chequeReceiptId
		&& lhs.userAuthorId == rhs.userAuthorId
		&& lhs.userReconciledId == rhs.userReconciledId
	}

}
