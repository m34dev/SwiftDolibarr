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
//  DolibarrBankAccount.swift
//  SwiftDolibarr
//
//  Created by William Mead on 27/11/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr bank or cash account.
///
/// Decoded from `GET /bankaccounts` or `GET /bankaccounts/{id}`. Adding a payment needs one: see ``DolibarrPayment/accountId``.
/// Its transactions are ``DolibarrBankAccountLine``s, listed with `GET /bankaccounts/{id}/lines`.
///
/// Read-only: encoding writes the decoded keys back, but creating or updating an account isn't supported.
///
/// - Note: Requires the **Banque** module to be activated in Dolibarr, and the `banque` `lire` right.
/// - SeeAlso: ``DolibarrPayment``
/// - SeeAlso: ``DolibarrBankAccountLine``
/// - SeeAlso: ``DolibarrBankTransfer``
/// - SeeAlso: ``DolibarrUserPermissionsBank``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrBankAccount: Hashable, Codable, DolibarrObject {

	// MARK: - Properties

	/// Bank account ID
	///
	/// - Mapped Dolibarr property: **id**
	public var id: String

	/// Short reference
	///
	/// - Mapped Dolibarr property: **ref**
	public var ref: String

	/// Label
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String

	/// Account type code: `0` savings, `1` current, `2` cash
	///
	/// - Mapped Dolibarr property: **type**, or **courant**
	public var typeCode: String?

	/// Whether the account is closed
	///
	/// - Mapped Dolibarr property: **clos**, or **status** (`1` closed)
	public var isClosed: Bool

	/// Account currency code, e.g. `EUR`
	///
	/// - Mapped Dolibarr property: **currency_code**
	public var currencyCode: String?

	/// Bank name
	///
	/// - Mapped Dolibarr property: **bank**
	public var bank: String?

	/// Current balance, excluding operations dated in the future
	///
	/// Dolibarr only computes it in `GET /bankaccounts` since v22, and in `GET /bankaccounts/{id}?includebalance=1` on Dolibarr develop.
	/// Older lists, and `GET /bankaccounts/{id}` up to v23, return an uncomputed `0`.
	/// `GET /bankaccounts/{id}/balance` (v21+) returns the balance as a number in every case.
	///
	/// - Mapped Dolibarr property: **balance**
	public var balance: String?

	/// Bank address
	///
	/// - Mapped Dolibarr property: **address**, or **domiciliation**
	public var bankAddress: String?

	/// IBAN
	///
	/// - Mapped Dolibarr property: **iban**, or **iban_prefix**
	public var iban: String?

	/// BIC or SWIFT code
	///
	/// - Mapped Dolibarr property: **bic**
	public var bic: String?

	/// Account number
	///
	/// - Mapped Dolibarr property: **number**
	public var number: String?

	/// Bank code, in countries using bank and branch codes
	///
	/// - Mapped Dolibarr property: **code_banque**
	public var bankCode: String?

	/// Branch code, in countries using bank and branch codes
	///
	/// - Mapped Dolibarr property: **code_guichet**
	public var branchCode: String?

	/// RIB key, in France
	///
	/// - Mapped Dolibarr property: **cle_rib**
	public var ribKey: String?

	/// Account owner name
	///
	/// - Mapped Dolibarr property: **owner_name**, or **proprio**
	public var ownerName: String?

	/// Account owner address
	///
	/// - Mapped Dolibarr property: **owner_address**
	public var ownerAddress: String?

	/// Account owner zip code
	///
	/// - Mapped Dolibarr property: **owner_zip**
	public var ownerZip: String?

	/// Account owner town
	///
	/// - Mapped Dolibarr property: **owner_town**
	public var ownerTown: String?

	/// Account owner country ID
	///
	/// - Mapped Dolibarr property: **owner_country_id**
	public var ownerCountryId: String?

	/// Bank country ID
	///
	/// - Mapped Dolibarr property: **country_id**
	public var countryId: String?

	/// Whether lines can be reconciled with bank statements, `nil` when not returned
	///
	/// - Mapped Dolibarr property: **rappro**
	public var isReconcilable: Bool?

	/// Minimum allowed balance
	///
	/// - Mapped Dolibarr property: **min_allowed**
	public var minAllowed: String?

	/// Minimum desired balance
	///
	/// - Mapped Dolibarr property: **min_desired**
	public var minDesired: String?

	/// Accounting account code
	///
	/// - Mapped Dolibarr property: **account_number**
	public var accountingAccount: String?

	/// Accountancy journal ID
	///
	/// - Mapped Dolibarr property: **fk_accountancy_journal**
	public var accountancyJournalId: String?

	/// Comment, HTML
	///
	/// - Mapped Dolibarr property: **comment**
	public var comment: String?

	/// Bank website URL
	///
	/// - Mapped Dolibarr property: **url**
	public var url: String?

	// MARK: - Computed properties

	/// Account type
	public var type: AccountType? {
		typeCode.flatMap(AccountType.init(rawValue:))
	}

	/// Whether this is a cash account, which only accepts `LIQ` lines
	public var isCash: Bool {
		type == .cash
	}

	/// Balance as a number
	public var balanceValue: Double? {
		balance.flatMap(Double.init)
	}

	/// Minimum allowed balance as a number
	public var minAllowedValue: Double? {
		minAllowed.flatMap(Double.init)
	}

	/// Minimum desired balance as a number
	public var minDesiredValue: Double? {
		minDesired.flatMap(Double.init)
	}

	// MARK: - Enums

	/// Kind of bank account
	public enum AccountType: String, Hashable, Sendable {
		/// Savings account
		case savings = "0"
		/// Current or credit card account
		case current = "1"
		/// Cash account
		case cash = "2"
	}

	enum CodingKeys: String, CodingKey {
		case id
		case ref
		case label
		case type
		case current = "courant"
		case closed = "clos"
		case status
		case currencyCode = "currency_code"
		case bank
		case balance
		case bankAddress = "address"
		case domiciliation
		case iban
		case ibanPrefix = "iban_prefix"
		case bic
		case number
		case bankCode = "code_banque"
		case branchCode = "code_guichet"
		case ribKey = "cle_rib"
		case ownerName = "owner_name"
		case proprio
		case ownerAddress = "owner_address"
		case ownerZip = "owner_zip"
		case ownerTown = "owner_town"
		case ownerCountryId = "owner_country_id"
		case countryId = "country_id"
		case isReconcilable = "rappro"
		case minAllowed = "min_allowed"
		case minDesired = "min_desired"
		case accountingAccount = "account_number"
		case accountancyJournalId = "fk_accountancy_journal"
		case comment
		case url
	}

	// MARK: - Inits

	public init(
		id: String = "",
		ref: String = "",
		label: String = "",
		typeCode: String? = nil,
		isClosed: Bool = false,
		currencyCode: String? = nil,
		bank: String? = nil,
		balance: String? = nil,
		bankAddress: String? = nil,
		iban: String? = nil,
		bic: String? = nil,
		number: String? = nil,
		bankCode: String? = nil,
		branchCode: String? = nil,
		ribKey: String? = nil,
		ownerName: String? = nil,
		ownerAddress: String? = nil,
		ownerZip: String? = nil,
		ownerTown: String? = nil,
		ownerCountryId: String? = nil,
		countryId: String? = nil,
		isReconcilable: Bool? = nil,
		minAllowed: String? = nil,
		minDesired: String? = nil,
		accountingAccount: String? = nil,
		accountancyJournalId: String? = nil,
		comment: String? = nil,
		url: String? = nil
	) {
		self.id = id
		self.ref = ref
		self.label = label
		self.typeCode = typeCode
		self.isClosed = isClosed
		self.currencyCode = currencyCode
		self.bank = bank
		self.balance = balance
		self.bankAddress = bankAddress
		self.iban = iban
		self.bic = bic
		self.number = number
		self.bankCode = bankCode
		self.branchCode = branchCode
		self.ribKey = ribKey
		self.ownerName = ownerName
		self.ownerAddress = ownerAddress
		self.ownerZip = ownerZip
		self.ownerTown = ownerTown
		self.ownerCountryId = ownerCountryId
		self.countryId = countryId
		self.isReconcilable = isReconcilable
		self.minAllowed = minAllowed
		self.minDesired = minDesired
		self.accountingAccount = accountingAccount
		self.accountancyJournalId = accountancyJournalId
		self.comment = comment
		self.url = url
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.id = try container.decode(MultiType.self, forKey: .id).stringValue
			self.ref = try container.decodeIfPresent(MultiType.self, forKey: .ref)?.stringValue ?? ""
			self.label = try container.decodeIfPresent(String.self, forKey: .label) ?? ""
			let typeCode = try container.decodeIfPresent(MultiType.self, forKey: .type) ?? container.decodeIfPresent(MultiType.self, forKey: .current)
			self.typeCode = typeCode.map(\.stringValue).flatMap { $0.isEmpty ? nil : $0 }
			let closed = try container.decodeIfPresent(MultiType.self, forKey: .closed) ?? container.decodeIfPresent(MultiType.self, forKey: .status)
			self.isClosed = closed?.intValue == 1
			self.currencyCode = try container.decodeIfPresent(String.self, forKey: .currencyCode).flatMap { $0.isEmpty ? nil : $0 }
			self.bank = try container.decodeIfPresent(String.self, forKey: .bank).flatMap { $0.isEmpty ? nil : $0 }
			self.balance = try container.decodeIfPresent(MultiType.self, forKey: .balance)?.stringValue
			self.bankAddress = try container.decodeNonEmptyStringIfPresent(forKey: .bankAddress) ?? container.decodeNonEmptyStringIfPresent(forKey: .domiciliation)
			self.iban = try container.decodeNonEmptyStringIfPresent(forKey: .iban) ?? container.decodeNonEmptyStringIfPresent(forKey: .ibanPrefix)
			self.bic = try container.decodeNonEmptyStringIfPresent(forKey: .bic)
			self.number = try container.decodeNonEmptyStringIfPresent(forKey: .number)
			self.bankCode = try container.decodeNonEmptyStringIfPresent(forKey: .bankCode)
			self.branchCode = try container.decodeNonEmptyStringIfPresent(forKey: .branchCode)
			self.ribKey = try container.decodeNonEmptyStringIfPresent(forKey: .ribKey)
			self.ownerName = try container.decodeNonEmptyStringIfPresent(forKey: .ownerName) ?? container.decodeNonEmptyStringIfPresent(forKey: .proprio)
			self.ownerAddress = try container.decodeNonEmptyStringIfPresent(forKey: .ownerAddress)
			self.ownerZip = try container.decodeNonEmptyStringIfPresent(forKey: .ownerZip)
			self.ownerTown = try container.decodeNonEmptyStringIfPresent(forKey: .ownerTown)
			self.ownerCountryId = try container.decodeIdIfPresent(forKey: .ownerCountryId)
			self.countryId = try container.decodeIdIfPresent(forKey: .countryId)
			self.isReconcilable = try container.decodeIfPresent(MultiType.self, forKey: .isReconcilable)?.intValue.map { $0 == 1 }
			self.minAllowed = try container.decodeNonEmptyStringIfPresent(forKey: .minAllowed)
			self.minDesired = try container.decodeNonEmptyStringIfPresent(forKey: .minDesired)
			self.accountingAccount = try container.decodeNonEmptyStringIfPresent(forKey: .accountingAccount)
			self.accountancyJournalId = try container.decodeIdIfPresent(forKey: .accountancyJournalId)
			self.comment = try container.decodeNonEmptyStringIfPresent(forKey: .comment)
			self.url = try container.decodeNonEmptyStringIfPresent(forKey: .url)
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

	public init(copying source: DolibarrBankAccount) {
		self.id = source.id
		self.ref = source.ref
		self.label = source.label
		self.typeCode = source.typeCode
		self.isClosed = source.isClosed
		self.currencyCode = source.currencyCode
		self.bank = source.bank
		self.balance = source.balance
		self.bankAddress = source.bankAddress
		self.iban = source.iban
		self.bic = source.bic
		self.number = source.number
		self.bankCode = source.bankCode
		self.branchCode = source.branchCode
		self.ribKey = source.ribKey
		self.ownerName = source.ownerName
		self.ownerAddress = source.ownerAddress
		self.ownerZip = source.ownerZip
		self.ownerTown = source.ownerTown
		self.ownerCountryId = source.ownerCountryId
		self.countryId = source.countryId
		self.isReconcilable = source.isReconcilable
		self.minAllowed = source.minAllowed
		self.minDesired = source.minDesired
		self.accountingAccount = source.accountingAccount
		self.accountancyJournalId = source.accountancyJournalId
		self.comment = source.comment
		self.url = source.url
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrBankAccount) {
		self.id = source.id
		self.ref = source.ref
		self.label = source.label
		self.typeCode = source.typeCode
		self.isClosed = source.isClosed
		self.currencyCode = source.currencyCode
		self.bank = source.bank
		self.balance = source.balance
		self.bankAddress = source.bankAddress
		self.iban = source.iban
		self.bic = source.bic
		self.number = source.number
		self.bankCode = source.bankCode
		self.branchCode = source.branchCode
		self.ribKey = source.ribKey
		self.ownerName = source.ownerName
		self.ownerAddress = source.ownerAddress
		self.ownerZip = source.ownerZip
		self.ownerTown = source.ownerTown
		self.ownerCountryId = source.ownerCountryId
		self.countryId = source.countryId
		self.isReconcilable = source.isReconcilable
		self.minAllowed = source.minAllowed
		self.minDesired = source.minDesired
		self.accountingAccount = source.accountingAccount
		self.accountancyJournalId = source.accountancyJournalId
		self.comment = source.comment
		self.url = source.url
	}

	// MARK: - Protocol methods

	public func hash(into hasher: inout Hasher) {
		hasher.combine(id)
		hasher.combine(ref)
		hasher.combine(label)
		hasher.combine(typeCode)
		hasher.combine(isClosed)
		hasher.combine(currencyCode)
		hasher.combine(bank)
		hasher.combine(balance)
		hasher.combine(bankAddress)
		hasher.combine(iban)
		hasher.combine(bic)
		hasher.combine(number)
		hasher.combine(bankCode)
		hasher.combine(branchCode)
		hasher.combine(ribKey)
		hasher.combine(ownerName)
		hasher.combine(ownerAddress)
		hasher.combine(ownerZip)
		hasher.combine(ownerTown)
		hasher.combine(ownerCountryId)
		hasher.combine(countryId)
		hasher.combine(isReconcilable)
		hasher.combine(minAllowed)
		hasher.combine(minDesired)
		hasher.combine(accountingAccount)
		hasher.combine(accountancyJournalId)
		hasher.combine(comment)
		hasher.combine(url)
	}

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(id, forKey: .id)
		try container.encode(ref, forKey: .ref)
		try container.encode(label, forKey: .label)
		try container.encodeIfPresent(typeCode, forKey: .type)
		try container.encode(isClosed ? "1" : "0", forKey: .closed)
		try container.encodeIfPresent(currencyCode, forKey: .currencyCode)
		try container.encodeIfPresent(bank, forKey: .bank)
		try container.encodeIfPresent(balance, forKey: .balance)
		try container.encodeIfPresent(bankAddress, forKey: .bankAddress)
		try container.encodeIfPresent(iban, forKey: .iban)
		try container.encodeIfPresent(bic, forKey: .bic)
		try container.encodeIfPresent(number, forKey: .number)
		try container.encodeIfPresent(bankCode, forKey: .bankCode)
		try container.encodeIfPresent(branchCode, forKey: .branchCode)
		try container.encodeIfPresent(ribKey, forKey: .ribKey)
		try container.encodeIfPresent(ownerName, forKey: .ownerName)
		try container.encodeIfPresent(ownerAddress, forKey: .ownerAddress)
		try container.encodeIfPresent(ownerZip, forKey: .ownerZip)
		try container.encodeIfPresent(ownerTown, forKey: .ownerTown)
		try container.encodeIfPresent(ownerCountryId, forKey: .ownerCountryId)
		try container.encodeIfPresent(countryId, forKey: .countryId)
		try container.encodeIfPresent(minAllowed, forKey: .minAllowed)
		try container.encodeIfPresent(minDesired, forKey: .minDesired)
		try container.encodeIfPresent(accountingAccount, forKey: .accountingAccount)
		try container.encodeIfPresent(accountancyJournalId, forKey: .accountancyJournalId)
		try container.encodeIfPresent(comment, forKey: .comment)
		try container.encodeIfPresent(url, forKey: .url)
		try container.encodeIfPresent(isReconcilable.map { $0 ? "1" : "0" }, forKey: .isReconcilable)
	}

	public static func == (lhs: DolibarrBankAccount, rhs: DolibarrBankAccount) -> Bool {
		lhs.id == rhs.id
		&& lhs.ref == rhs.ref
		&& lhs.label == rhs.label
		&& lhs.typeCode == rhs.typeCode
		&& lhs.isClosed == rhs.isClosed
		&& lhs.currencyCode == rhs.currencyCode
		&& lhs.bank == rhs.bank
		&& lhs.balance == rhs.balance
		&& lhs.bankAddress == rhs.bankAddress
		&& lhs.iban == rhs.iban
		&& lhs.bic == rhs.bic
		&& lhs.number == rhs.number
		&& lhs.bankCode == rhs.bankCode
		&& lhs.branchCode == rhs.branchCode
		&& lhs.ribKey == rhs.ribKey
		&& lhs.ownerName == rhs.ownerName
		&& lhs.ownerAddress == rhs.ownerAddress
		&& lhs.ownerZip == rhs.ownerZip
		&& lhs.ownerTown == rhs.ownerTown
		&& lhs.ownerCountryId == rhs.ownerCountryId
		&& lhs.countryId == rhs.countryId
		&& lhs.isReconcilable == rhs.isReconcilable
		&& lhs.minAllowed == rhs.minAllowed
		&& lhs.minDesired == rhs.minDesired
		&& lhs.accountingAccount == rhs.accountingAccount
		&& lhs.accountancyJournalId == rhs.accountancyJournalId
		&& lhs.comment == rhs.comment
		&& lhs.url == rhs.url
	}

}
