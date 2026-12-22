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
/// such as ``thirdPartyId``, ``ref``, financial totals, multicurrency and
/// incoterms details, the PDF model and last generated document, and ``linkedObjectsIds``
/// for cross-referencing related documents.
///
/// ## Overview
///
/// Concrete subclasses are ``DolibarrContract`` and ``DolibarrShipment``. Quotes, orders and invoices
/// inherit from it through ``CommonPayableCommercialTransactionObject``, which adds their payment details.
///
/// - SeeAlso: ``DolibarrCommercialTransaction``
/// - SeeAlso: ``CommonPayableCommercialTransactionObject``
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

	/// Commercial transaction external reference, set by an external system
	///
	/// - Mapped Dolibarr property: **ref_ext**
	/// - Note: Only encoded by ``DolibarrQuote``, ``DolibarrOrder``, ``DolibarrInvoice``, ``DolibarrSupplierOrder``,
	///   ``DolibarrSupplierInvoice`` and ``DolibarrContract``.
	public var refExt: String?

	/// Multicurrency exchange rate, with the **Multicurrency** module
	///
	/// - Mapped Dolibarr property: **multicurrency_tx**
	/// - Note: Only encoded by ``DolibarrQuote``, ``DolibarrOrder``, ``DolibarrSupplierOrder``,
	///   ``DolibarrSupplierInvoice`` and ``DolibarrContract`` (v25+). Dolibarr only saves it when creating the object, and uses the
	///   currency's current rate when it is not sent.
	public var multicurrencyRate: String?

	/// Total amount excluding tax, in the transaction currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ht**
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalExclTax: String?

	/// Total tax amount, in the transaction currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_tva**
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalTax: String?

	/// Total amount including tax, in the transaction currency
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ttc**
	/// - Note: Read-only, never encoded.
	public var multicurrencyTotalInclTax: String?

	/// Total of local tax 1
	///
	/// - Mapped Dolibarr property: **total_localtax1**
	/// - Note: Read-only, never encoded. Computed by Dolibarr from the lines.
	public var totalLocalTax1: String?

	/// Total of local tax 2
	///
	/// - Mapped Dolibarr property: **total_localtax2**
	/// - Note: Read-only, never encoded. Computed by Dolibarr from the lines.
	public var totalLocalTax2: String?

	/// Incoterms ID, with the **Incoterms** module
	///
	/// - Mapped Dolibarr property: **fk_incoterms**
	/// - Note: Only encoded by ``DolibarrQuote``, ``DolibarrOrder``, ``DolibarrSupplierOrder``,
	///   ``DolibarrSupplierInvoice`` and ``DolibarrShipment``. Dolibarr only saves it when creating the object.
	public var incotermsId: String?

	/// Incoterms location, with the **Incoterms** module
	///
	/// - Mapped Dolibarr property: **location_incoterms**
	/// - Note: Encoded by the same objects as ``incotermsId``, and also only saved when creating the object.
	public var incotermsLocation: String?

	/// Incoterms label, with the **Incoterms** module
	///
	/// - Mapped Dolibarr property: **label_incoterms**
	/// - Note: Read-only, never encoded.
	public var incotermsLabel: String?

	/// PDF model name
	///
	/// - Mapped Dolibarr property: **model_pdf**
	/// - Note: Encoded by all the subclasses. ``DolibarrSupplierInvoice`` only has it saved on update.
	public var pdfModel: String?

	/// Last generated main document path
	///
	/// - Mapped Dolibarr property: **last_main_doc**
	/// - Note: Encoded by all the subclasses except ``DolibarrShipment``, where it is read-only.
	public var lastMainDoc: String?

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

	/// Multicurrency exchange rate as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyRateValue: Double? {
		multicurrencyRate.flatMap(Double.init)
	}

	/// Total amount excluding tax in the transaction currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalExclTaxValue: Double? {
		multicurrencyTotalExclTax.flatMap(Double.init)
	}

	/// Total tax amount in the transaction currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalTaxValue: Double? {
		multicurrencyTotalTax.flatMap(Double.init)
	}

	/// Total amount including tax in the transaction currency as a number, `nil` when unset or the value can't be parsed
	public var multicurrencyTotalInclTaxValue: Double? {
		multicurrencyTotalInclTax.flatMap(Double.init)
	}

	/// Total of local tax 1 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax1Value: Double? {
		totalLocalTax1.flatMap(Double.init)
	}

	/// Total of local tax 2 as a number, `nil` when unset or the value can't be parsed
	public var totalLocalTax2Value: Double? {
		totalLocalTax2.flatMap(Double.init)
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
		case refExt = "ref_ext"
		case multicurrencyRate = "multicurrency_tx"
		case multicurrencyTotalExclTax = "multicurrency_total_ht"
		case multicurrencyTotalTax = "multicurrency_total_tva"
		case multicurrencyTotalInclTax = "multicurrency_total_ttc"
		case totalLocalTax1 = "total_localtax1"
		case totalLocalTax2 = "total_localtax2"
		case incotermsId = "fk_incoterms"
		case incotermsLocation = "location_incoterms"
		case incotermsLabel = "label_incoterms"
		case pdfModel = "model_pdf"
		case lastMainDoc = "last_main_doc"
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
		self.thirdPartyId = thirdPartyId
		self.ref = ref
		self.totalExclTax = totalExclTax
		self.totalTax = totalTax
		self.totalInclTax = totalInclTax
		self.multicurrencyCode = multicurrencyCode
		self.projectId = projectId
		self.linkedObjectsIds = linkedObjectsIds
		self.refExt = refExt
		self.multicurrencyRate = multicurrencyRate
		self.multicurrencyTotalExclTax = multicurrencyTotalExclTax
		self.multicurrencyTotalTax = multicurrencyTotalTax
		self.multicurrencyTotalInclTax = multicurrencyTotalInclTax
		self.totalLocalTax1 = totalLocalTax1
		self.totalLocalTax2 = totalLocalTax2
		self.incotermsId = incotermsId
		self.incotermsLocation = incotermsLocation
		self.incotermsLabel = incotermsLabel
		self.pdfModel = pdfModel
		self.lastMainDoc = lastMainDoc
		super.init(
			id: id,
			statusCode: statusCode,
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
			// A string, or a number when Dolibarr casts the value, as for the ID
			self.thirdPartyId = try container.decode(MultiType.self, forKey: .thirdPartyId).stringValue
			self.ref = try container.decode(MultiType.self, forKey: .ref).stringValue
			// A missing or null total decodes as zero: Dolibarr leaves the totals of a shipment without an order unset
			self.totalExclTax = try container.decodeIfPresent(MultiType.self, forKey: .totalExclTax)?.stringValue ?? "0.00"
			self.totalTax = try container.decodeIfPresent(MultiType.self, forKey: .totalTax)?.stringValue ?? "0.00"
			self.totalInclTax = try container.decodeIfPresent(MultiType.self, forKey: .totalInclTax)?.stringValue ?? "0.00"
			self.multicurrencyCode = try container.decodeIfPresent(MultiType.self, forKey: .multicurrencyCode)?.stringValue
			self.projectId = try container.decodeIdIfPresent(forKey: .projectId)
			if let dictlinkedObjectsIds = try? container.decode([String: [String: String]].self, forKey: .linkedObjectsIds) {
				self.linkedObjectsIds = dictlinkedObjectsIds
			} else {
				self.linkedObjectsIds = nil
			}
			self.refExt = try container.decodeNonEmptyStringIfPresent(forKey: .refExt)
			self.multicurrencyRate = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyRate)
			self.multicurrencyTotalExclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalExclTax)
			self.multicurrencyTotalTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalTax)
			self.multicurrencyTotalInclTax = try container.decodeNonEmptyStringIfPresent(forKey: .multicurrencyTotalInclTax)
			self.totalLocalTax1 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax1)
			self.totalLocalTax2 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax2)
			self.incotermsId = try container.decodeIdIfPresent(forKey: .incotermsId)
			self.incotermsLocation = try container.decodeNonEmptyStringIfPresent(forKey: .incotermsLocation)
			self.incotermsLabel = try container.decodeNonEmptyStringIfPresent(forKey: .incotermsLabel)
			// An empty string is kept, as most subclasses encode it
			self.pdfModel = try container.decodeIfPresent(MultiType.self, forKey: .pdfModel)?.stringValue
			self.lastMainDoc = try container.decodeIfPresent(MultiType.self, forKey: .lastMainDoc)?.stringValue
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
		self.refExt = source.refExt
		self.multicurrencyRate = source.multicurrencyRate
		self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
		self.multicurrencyTotalTax = source.multicurrencyTotalTax
		self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
		self.totalLocalTax1 = source.totalLocalTax1
		self.totalLocalTax2 = source.totalLocalTax2
		self.incotermsId = source.incotermsId
		self.incotermsLocation = source.incotermsLocation
		self.incotermsLabel = source.incotermsLabel
		self.pdfModel = source.pdfModel
		self.lastMainDoc = source.lastMainDoc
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
		self.refExt = source.refExt
		self.multicurrencyRate = source.multicurrencyRate
		self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
		self.multicurrencyTotalTax = source.multicurrencyTotalTax
		self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
		self.totalLocalTax1 = source.totalLocalTax1
		self.totalLocalTax2 = source.totalLocalTax2
		self.incotermsId = source.incotermsId
		self.incotermsLocation = source.incotermsLocation
		self.incotermsLabel = source.incotermsLabel
		self.pdfModel = source.pdfModel
		self.lastMainDoc = source.lastMainDoc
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
		hasher.combine(optional: refExt)
		hasher.combine(optional: multicurrencyRate)
		hasher.combine(optional: multicurrencyTotalExclTax)
		hasher.combine(optional: multicurrencyTotalTax)
		hasher.combine(optional: multicurrencyTotalInclTax)
		hasher.combine(optional: totalLocalTax1)
		hasher.combine(optional: totalLocalTax2)
		hasher.combine(optional: incotermsId)
		hasher.combine(optional: incotermsLocation)
		hasher.combine(optional: incotermsLabel)
		hasher.combine(optional: pdfModel)
		hasher.combine(optional: lastMainDoc)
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
		&& refExt == other.refExt
		&& multicurrencyRate == other.multicurrencyRate
		&& multicurrencyTotalExclTax == other.multicurrencyTotalExclTax
		&& multicurrencyTotalTax == other.multicurrencyTotalTax
		&& multicurrencyTotalInclTax == other.multicurrencyTotalInclTax
		&& totalLocalTax1 == other.totalLocalTax1
		&& totalLocalTax2 == other.totalLocalTax2
		&& incotermsId == other.incotermsId
		&& incotermsLocation == other.incotermsLocation
		&& incotermsLabel == other.incotermsLabel
		&& pdfModel == other.pdfModel
		&& lastMainDoc == other.lastMainDoc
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
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		try super.encode(to: encoder)
	}

	// MARK: - Encoding helpers

	/// Encodes ``refExt``.
	///
	/// ``encode(to:)`` doesn't send it: subclasses that write the external reference call this in their own `encode(to:)`.
	final func encodeRefExt(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfPresentAndNotEmpty(refExt, forKey: .refExt)
	}

	/// Encodes ``multicurrencyRate``.
	///
	/// ``encode(to:)`` doesn't send it: Dolibarr keeps the rate it receives when creating an object instead of
	/// using the currency's current rate. Subclasses that write the rate call this in their own `encode(to:)`.
	final func encodeMulticurrencyRate(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfPresentAndNotEmpty(multicurrencyRate, forKey: .multicurrencyRate)
	}

	/// Encodes ``incotermsId`` and ``incotermsLocation``.
	///
	/// ``encode(to:)`` doesn't send them: subclasses that write the incoterms call this in their own `encode(to:)`.
	final func encodeIncoterms(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfPresentAndNotEmpty(incotermsId, forKey: .incotermsId)
		try container.encodeIfPresentAndNotEmpty(incotermsLocation, forKey: .incotermsLocation)
	}

	/// Encodes ``lastMainDoc``, including when it is empty.
	///
	/// ``encode(to:)`` doesn't send it: ``DolibarrShipment`` treats it as read-only. The other subclasses call this
	/// in their own `encode(to:)`.
	final func encodeLastMainDoc(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfPresent(lastMainDoc, forKey: .lastMainDoc)
	}

}
