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
//  DolibarrBankTransfer.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//

import Foundation

/// An internal transfer between two Dolibarr bank or cash accounts.
///
/// Encoded as the body of `POST /bankaccounts/transfer`, which adds a line to each account:
/// money out of ``fromAccountId`` and money in to ``toAccountId``, both labeled ``label``,
/// of type `PRE` and `VIR`, or `LIQ` when either account is a cash account.
/// The response decodes as ``DolibarrBankTransferResult``.
///
/// - Note: Requires the **Banque** module to be activated in Dolibarr. The route checks the `banque` `configurer` right,
///   not `transfer`: see ``DolibarrUserPermissionsBank/canTransfer``.
/// - SeeAlso: ``DolibarrBankAccount``
/// - SeeAlso: ``DolibarrBankAccountLine``
public struct DolibarrBankTransfer: Encodable, Hashable, Sendable {

	// MARK: - Properties

	/// Source bank account ID
	///
	/// - Mapped Dolibarr property: **bankaccount_from_id**
	public var fromAccountId: String

	/// Destination bank account ID, different from ``fromAccountId``
	///
	/// - Mapped Dolibarr property: **bankaccount_to_id**
	public var toAccountId: String

	/// Transfer date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date**
	public var dateTimestamp: Int?

	/// Label of both lines
	///
	/// - Mapped Dolibarr property: **description**
	public var label: String

	/// Positive amount, in the source account currency
	///
	/// - Mapped Dolibarr property: **amount**
	public var amount: String

	/// Positive amount in the destination account currency, required when the two accounts don't share the same currency
	///
	/// - Mapped Dolibarr property: **amount_to**
	public var amountTo: String?

	/// Cheque or transfer number, set on both lines
	///
	/// - Mapped Dolibarr property: **cheque_number**
	public var chequeNumber: String?

	// MARK: - Computed properties

	/// Transfer date
	public var date: Date? {
		get {
			guard let dateTimestamp else { return nil }
			return Date(timeIntervalSince1970: TimeInterval(dateTimestamp))
		}
		set {
			dateTimestamp = newValue.map { Int($0.timeIntervalSince1970) }
		}
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case fromAccountId = "bankaccount_from_id"
		case toAccountId = "bankaccount_to_id"
		case date
		case label = "description"
		case amount
		case amountTo = "amount_to"
		case chequeNumber = "cheque_number"
	}

	// MARK: - Inits

	public init(
		fromAccountId: String = "",
		toAccountId: String = "",
		dateTimestamp: Int? = nil,
		label: String = "",
		amount: String = "",
		amountTo: String? = nil,
		chequeNumber: String? = nil
	) {
		self.fromAccountId = fromAccountId
		self.toAccountId = toAccountId
		self.dateTimestamp = dateTimestamp
		self.label = label
		self.amount = amount
		self.amountTo = amountTo
		self.chequeNumber = chequeNumber
	}

	// MARK: - Protocol methods

	/// Encodes the `POST /bankaccounts/transfer` body
	///
	/// Unset or unusable values are left out rather than checked: Dolibarr refuses the body when a required one is missing.
	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfPresent(Int(fromAccountId), forKey: .fromAccountId)
		try container.encodeIfPresent(Int(toAccountId), forKey: .toAccountId)
		try container.encodeIfPresentAndNotZero(dateTimestamp, forKey: .date)
		try container.encodeIfNotEmpty(label.trimmingCharacters(in: .whitespacesAndNewlines), forKey: .label)
		try container.encodeIfPresent(Self.decimal(amount), forKey: .amount)
		try container.encodeIfPresent(amountTo.flatMap(Self.decimal), forKey: .amountTo)
		try container.encodeIfPresentAndNotEmpty(chequeNumber, forKey: .chequeNumber)
	}

	// MARK: - Private methods

	/// Amount as a number, the type Dolibarr reads
	private static func decimal(_ amount: String) -> Decimal? {
		Decimal(string: amount.trimmingCharacters(in: .whitespaces), locale: Locale(identifier: "en_US_POSIX"))
	}

}

/// The response of `POST /bankaccounts/transfer`, with the IDs of the two lines it added.
///
/// - SeeAlso: ``DolibarrBankTransfer``
/// - SeeAlso: ``DolibarrBankAccountLine``
public struct DolibarrBankTransferResult: Decodable, Hashable, Sendable {

	// MARK: - Properties

	/// ID of the line added to the source account
	///
	/// - Mapped Dolibarr property: **success.bank_id_from**
	public var fromLineId: String?

	/// ID of the line added to the destination account
	///
	/// - Mapped Dolibarr property: **success.bank_id_to**
	public var toLineId: String?

	/// Message, untranslated
	///
	/// - Mapped Dolibarr property: **success.message**
	public var message: String?

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case success
	}

	enum SuccessCodingKeys: String, CodingKey {
		case fromLineId = "bank_id_from"
		case toLineId = "bank_id_to"
		case message
	}

	// MARK: - Inits

	public init(fromLineId: String? = nil, toLineId: String? = nil, message: String? = nil) {
		self.fromLineId = fromLineId
		self.toLineId = toLineId
		self.message = message
	}

	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		let success = try container.nestedContainer(keyedBy: SuccessCodingKeys.self, forKey: .success)
		self.fromLineId = try success.decodeIdIfPresent(forKey: .fromLineId)
		self.toLineId = try success.decodeIdIfPresent(forKey: .toLineId)
		self.message = try success.decodeIfPresent(String.self, forKey: .message)
	}

}
