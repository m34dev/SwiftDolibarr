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
//  CommonCommercialTransactionObject.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/02/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// Base class for Dolibarr commercial transaction objects.
///
/// Extends ``CommonBusinessObject`` with transaction-specific properties
/// such as ``thirdPartyId``, ``ref``, financial totals, and
/// ``linkedObjectsIds`` for cross-referencing related documents.
///
/// ## Overview
///
/// Concrete subclasses include ``DolibarrQuote``, ``DolibarrOrder``,
/// ``DolibarrInvoice``, ``DolibarrContract``, and ``DolibarrShipment``.
///
/// - SeeAlso: ``DolibarrCommercialTransaction``
/// - SeeAlso: ``CommonCommercialTransactionObjectLine``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public class CommonCommercialTransactionObject: CommonBusinessObject, DolibarrCommercialTransaction {

	// MARK: - Properties

	// Required

	/// Associated third party ID
	///
	/// - Mapped Dolibarr property: **socid**
	public var thirdPartyId: String

	/// Commercial transaction reference
	public var ref: String

	/// Total amount excluding tax
	///
	/// - Mapped Dolibarr property: **total_ht**
	public var totalExclTax: String

	/// Total tax amount
	///
	/// - Mapped Dolibarr property: **total_tva**
	public var totalTax: String

	/// Total amount including tax
	///
	/// - Mapped Dolibarr property: **total_ttc**
	public var totalInclTax: String

	// Optional

	/// Commercial transaction multicurrency code
	///
	/// - Mapped Dolibarr property: **multicurrency_code**
	public var multicurrencyCode: String?

	/// Associated project ID
	///
	/// - Mapped Dolibarr property: **fk_project**
	public var projectId: String?

	/// Linked objects IDs dictionary
	public var linkedObjectsIds: [String: [String: String]]?

	// Computed

	/// Linked quote IDs
	public var linkedQuotesIds: [String: String]? {
		return linkedObjectsIds?["propal"]
	}

	/// Linked order IDs
	public var linkedOrdersIds: [String: String]? {
		return linkedObjectsIds?["commande"]
	}

	/// Linked intervention IDs
	public var linkedInterventionIds: [String: String]? {
		return linkedObjectsIds?["fichinter"]
	}

	/// Linked invoice IDs
	public var linkedInvoiceIds: [String: String]? {
		return linkedObjectsIds?["facture"]
	}

	/// Linked contract IDs
	public var linkedContractIds: [String: String]? {
		return linkedObjectsIds?["contrat"]
	}

	/// Linked shipment IDs
	public var linkedShipmentIds: [String: String]? {
		return linkedObjectsIds?["shipping"]
	}

	/// Total amount excluding tax as a number, `0` when the value can't be parsed
	public var totalExclTaxValue: Double {
		Double(totalExclTax) ?? 0
	}

	/// Total tax amount as a number, `0` when the value can't be parsed
	public var totalTaxValue: Double {
		Double(totalTax) ?? 0
	}

	/// Total amount including tax as a number, `0` when the value can't be parsed
	public var totalInclTaxValue: Double {
		Double(totalInclTax) ?? 0
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case thirdPartyId = "socid"
		case ref = "ref"
		case totalExclTax = "total_ht"
		case totalTax = "total_tva"
		case totalInclTax = "total_ttc"
		case multicurrencyCode = "multicurrency_code"
		case projectId = "fk_project"
		case linkedObjectsIds = "linkedObjectsIds"
	}

	// MARK: - Inits

	public init(
		thirdPartyId: String = "",
		statusCode: String = "",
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
		self.thirdPartyId = thirdPartyId
		self.ref = ref
		self.totalExclTax = totalExclTax
		self.totalTax = totalTax
		self.totalInclTax = totalInclTax
		self.multicurrencyCode = multicurrencyCode
		self.projectId = projectId
		self.linkedObjectsIds = linkedObjectsIds
		super.init(
			id: id,
			statusCode: statusCode,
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
			// A string, or a number when Dolibarr casts the value, as for the ID
			self.thirdPartyId = try container.decode(MultiType.self, forKey: .thirdPartyId).stringValue
			self.ref = try container.decode(MultiType.self, forKey: .ref).stringValue
			// A missing or null total decodes as zero: Dolibarr leaves the totals of a shipment without an order unset
			self.totalExclTax = try container.decodeIfPresent(MultiType.self, forKey: .totalExclTax)?.stringValue ?? "0.00"
			self.totalTax = try container.decodeIfPresent(MultiType.self, forKey: .totalTax)?.stringValue ?? "0.00"
			self.totalInclTax = try container.decodeIfPresent(MultiType.self, forKey: .totalInclTax)?.stringValue ?? "0.00"
			self.multicurrencyCode = try container.decodeIfPresent(String.self, forKey: .multicurrencyCode)
			self.projectId = try container.decodeIdIfPresent(forKey: .projectId)
			if let dictlinkedObjectsIds = try? container.decode([String: [String: String]].self, forKey: .linkedObjectsIds) {
				self.linkedObjectsIds = dictlinkedObjectsIds
			} else {
				self.linkedObjectsIds = nil
			}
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

    public init(copying source: CommonCommercialTransactionObject) {
        self.thirdPartyId = source.thirdPartyId
        self.ref = source.ref
        self.totalExclTax = source.totalExclTax
        self.totalTax = source.totalTax
        self.totalInclTax = source.totalInclTax
        self.multicurrencyCode = source.multicurrencyCode
        self.projectId = source.projectId
        self.linkedObjectsIds = source.linkedObjectsIds
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: CommonCommercialTransactionObject) {
        self.thirdPartyId = source.thirdPartyId
        self.ref = source.ref
        self.totalExclTax = source.totalExclTax
        self.totalTax = source.totalTax
        self.totalInclTax = source.totalInclTax
        self.multicurrencyCode = source.multicurrencyCode
        self.projectId = source.projectId
        self.linkedObjectsIds = source.linkedObjectsIds
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(thirdPartyId)
		hasher.combine(ref)
		hasher.combine(totalExclTax)
		hasher.combine(totalTax)
		hasher.combine(totalInclTax)
		hasher.combine(optional: multicurrencyCode)
		hasher.combine(optional: projectId)
		hasher.combine(optional: linkedObjectsIds)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? CommonCommercialTransactionObject else { return false }
		return thirdPartyId == other.thirdPartyId
		&& ref == other.ref
		&& totalExclTax == other.totalExclTax
		&& totalTax == other.totalTax
		&& totalInclTax == other.totalInclTax
		&& multicurrencyCode == other.multicurrencyCode
		&& projectId == other.projectId
		&& linkedObjectsIds == other.linkedObjectsIds
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotEmpty(thirdPartyId, forKey: .thirdPartyId)
		try container.encodeIfNotEmpty(ref, forKey: .ref)
		try container.encode(totalExclTax, forKey: .totalExclTax)
		try container.encode(totalTax, forKey: .totalTax)
		try container.encode(totalInclTax, forKey: .totalInclTax)
		try container.encodeIfPresent(multicurrencyCode, forKey: .multicurrencyCode)
		try container.encodeIfPresent(projectId, forKey: .projectId)
		try container.encodeIfPresent(linkedObjectsIds, forKey: .linkedObjectsIds)
		try super.encode(to: encoder)
	}

}
