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
//  DolibarrBankAccountLineLink.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//


import Foundation

/// A link from a Dolibarr bank account line to the object it records: a payment, a third party, a transfer…
///
/// Decoded from `GET /bankaccounts/{id}/lines/{line_id}/links`. Older Dolibarr versions also return each value
/// under a numeric key, which is ignored.
///
/// - Note: Requires the **Banque** module to be activated in Dolibarr, and the `banque` `lire` right.
/// - SeeAlso: ``DolibarrBankAccountLine``
public struct DolibarrBankAccountLineLink: Codable, Hashable, Sendable {

	// MARK: - Properties

	/// ID of the linked object, e.g. the payment or third party ID
	///
	/// - Mapped Dolibarr property: **url_id**
	public var objectId: String

	/// Relative URL of the linked object's page in the Dolibarr web interface
	///
	/// - Mapped Dolibarr property: **url**
	public var url: String?

	/// Label, e.g. the payment reference or the third party name
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String?

	/// Kind of linked object, e.g. `payment`, kept as returned: read it with ``type``
	///
	/// - Mapped Dolibarr property: **type**
	public var typeCode: String

	/// Bank line ID
	///
	/// - Mapped Dolibarr property: **fk_bank**
	public var lineId: String?

	// MARK: - Computed properties

	/// Kind of linked object, `nil` for a kind not listed in ``LinkType``
	public var type: LinkType? {
		LinkType(rawValue: typeCode)
	}

	// MARK: - Enums

	/// Kind of object a bank line links to
	public enum LinkType: String, Hashable, Sendable, CaseIterable {
		/// Customer invoice payment, ``DolibarrPayment``
		case payment
		/// Supplier invoice payment, ``DolibarrPayment``
		case paymentSupplier = "payment_supplier"
		/// Social or fiscal contribution payment
		case socialContributionPayment = "payment_sc"
		/// VAT payment
		case vatPayment = "payment_vat"
		/// Salary payment
		case salaryPayment = "payment_salary"
		/// Expense report payment
		case expenseReportPayment = "payment_expensereport"
		/// Donation payment
		case donationPayment = "payment_donation"
		/// Loan payment
		case loanPayment = "payment_loan"
		/// Miscellaneous payment
		case variousPayment = "payment_various"
		/// Third party, ``DolibarrThirdParty``, of an invoice or miscellaneous payment
		case company
		/// User, ``DolibarrUser``, of a salary, expense report or contribution payment
		case user
		/// Member
		case member
		/// Social or fiscal contribution
		case socialContribution = "sc"
		/// VAT declaration
		case vat
		/// Loan
		case loan
		/// Internal transfer: the other line of a ``DolibarrBankTransfer``
		case bankTransfer = "banktransfert"
		/// Direct debit order
		case directDebit = "direct-debit"
		/// Credit transfer order
		case creditTransfer = "credit-transfer"
	}

	enum CodingKeys: String, CodingKey {
		case objectId = "url_id"
		case url
		case label
		case typeCode = "type"
		case lineId = "fk_bank"
	}

	// MARK: - Inits

	public init(
		objectId: String = "",
		url: String? = nil,
		label: String? = nil,
		typeCode: String = "",
		lineId: String? = nil
	) {
		self.objectId = objectId
		self.url = url
		self.label = label
		self.typeCode = typeCode
		self.lineId = lineId
	}

	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.objectId = try container.decodeIfPresent(MultiType.self, forKey: .objectId)?.stringValue ?? ""
		self.url = try container.decodeIfPresent(String.self, forKey: .url).flatMap { $0.isEmpty ? nil : $0 }
		self.label = try container.decodeIfPresent(MultiType.self, forKey: .label)?.stringValue
		self.typeCode = try container.decodeIfPresent(String.self, forKey: .typeCode) ?? ""
		self.lineId = try container.decodeIdIfPresent(forKey: .lineId)
	}

}
