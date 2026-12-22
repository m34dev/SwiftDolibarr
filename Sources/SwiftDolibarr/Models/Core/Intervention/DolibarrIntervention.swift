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
//  DolibarrIntervention.swift
//  SwiftDolibarr
//
//  Created by William Mead on 06/12/2024.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr intervention (field service) object.
///
/// Maps to the Dolibarr `/interventions` REST API endpoint. An intervention
/// is linked to a third party via ``thirdPartyId`` and can optionally be associated
/// with a project or contract.
///
/// ## Overview
///
/// Each intervention has a ``status``, optional ``DolibarrInterventionLine`` items,
/// start/end dates, and duration.
///
/// - Note: Requires the **Fichinter** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrInterventionLine``
/// - SeeAlso: ``DolibarrContract``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrIntervention: CommonBusinessObject {

	// MARK: - Properties

	// Required

	/// Associated third party ID
	///
	/// - Mapped Dolibarr property: **socid**
	public var thirdPartyId: String

	/// Intervention reference
	public var ref: String

	/// Intervention lines
	public var lines: [DolibarrInterventionLine]

	// Optional

	/// Associated contract ID
	///
	/// - Mapped Dolibarr property: **fk_contrat**
	public var contractId: String?

	/// Associated project ID
	///
	/// - Mapped Dolibarr property: **fk_project**
	public var projectId: String?

	/// Intervention start date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **dateo**
	public var dateStart: Int?

	/// Intervention end date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **datee**
	public var dateEnd: Int?

	/// Intervention duration in seconds
	///
	/// - Mapped Dolibarr property: **duration**
	public var durationSeconds: String?

	/// Intervention description
	public var description: String?

	/// Intervention client reference
	///
	/// - Mapped Dolibarr property: **ref_client**
	public var customerRef: String?

	/// Intervention last generated main document path
	///
	/// - Mapped Dolibarr property: **last_main_doc**
	public var lastMainDoc: String?

	/// Intervention external contact IDs
	///
	/// - Mapped Dolibarr property: **contacts_ids**
	/// - Note: Read-only, never encoded. Dolibarr returns the IDs by default, and all the contact properties with
	///   `contact_list=0`, of which only the ID is decoded.
	public var externalContactIds: [String]?

	/// Intervention internal contact IDs
	///
	/// - Mapped Dolibarr property: **contacts_ids_internal**
	/// - Note: Read-only, never encoded. Dolibarr returns the IDs by default, and all the contact properties with
	///   `contact_list=0`, of which only the ID is decoded.
	public var internalContactIds: [String]?

	/// Intervention closed date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **datet**
	public var dateClose: Int?

	/// Intervention PDF model name
	///
	/// - Mapped Dolibarr property: **model_pdf**
	///
	/// - Note: Only saved when creating the intervention: `PUT /interventions/{id}` ignores it.
	public var pdfModel: String?

	/// Intervention signature status code: `0` not signed, `1` signed by sender, `2` signed by receiver,
	/// `3` signed online by receiver, `9` signed by all
	///
	/// - Mapped Dolibarr property: **signed_status**
	///
	/// - Note: Read-only, never encoded. Returned by Dolibarr v21+.
	public var signedStatusCode: String?

	/// Linked objects IDs dictionary, by object type
	///
	/// - Mapped Dolibarr property: **linkedObjectsIds**
	///
	/// - Note: Read-only, never encoded. The interventions list only returns it with `loadlinkedobjects=1`, on Dolibarr v23+.
	public var linkedObjectsIds: [String: [String: String]]?

	// Computed

	/// Associated intervention status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.interventions.first(where: { $0.code == statusCode }) else { return .unknown }
		return status
	}

	/// Intervention closed date
	public var dateClosed: Date? {
		Self.date(from: dateClose)
	}

	/// Intervention start date
	public var dateStarted: Date? {
		Self.date(from: dateStart)
	}

	/// Intervention end date
	public var dateEnded: Date? {
		Self.date(from: dateEnd)
	}

	/// Intervention duration as a `Duration`
	public var duration: Duration? {
		guard let durationSeconds, let seconds = Double(durationSeconds) else { return nil }
		return .seconds(seconds)
	}

	// Deprecated

	@available(*, deprecated, renamed: "customerRef")
	public var clientRef: String? {
		get { customerRef }
		set { customerRef = newValue }
	}

	@available(*, deprecated, renamed: "creationTimestamp")
	public var dateCreate: Int? {
		get { creationTimestamp }
		set { creationTimestamp = newValue }
	}

	@available(*, deprecated, renamed: "modificationTimestamp")
	public var dateModify: Int? {
		get { modificationTimestamp }
		set { modificationTimestamp = newValue }
	}

	@available(*, deprecated, renamed: "validationTimestamp")
	public var dateValidate: Int? {
		get { validationTimestamp }
		set { validationTimestamp = newValue }
	}

	@available(*, deprecated, renamed: "creationUserId")
	public var userCreateId: String? {
		get { creationUserId }
		set { creationUserId = newValue }
	}

	@available(*, deprecated, renamed: "modificationUserId")
	public var userModifyId: String? {
		get { modificationUserId }
		set { modificationUserId = newValue }
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case thirdPartyId = "socid"
		case ref
		case contractId = "fk_contrat"
		case projectId = "fk_project"
		case dateStart = "dateo"
		case dateEnd = "datee"
		case durationSeconds = "duration"
		case description
		case customerRef = "ref_client"
		case lastMainDoc = "last_main_doc"
		case lines
		case externalContactIds = "contacts_ids"
		case internalContactIds = "contacts_ids_internal"
		case dateClose = "datet"
		case pdfModel = "model_pdf"
		case signedStatusCode = "signed_status"
		case linkedObjectsIds
	}

	// MARK: - Inits

	public init(
		thirdPartyId: String = "",
		ref: String = "",
		lines: [DolibarrInterventionLine] = [],
		contractId: String? = nil,
		projectId: String? = nil,
		dateStart: Int? = nil,
		dateEnd: Int? = nil,
		durationSeconds: String? = nil,
		description: String? = nil,
		customerRef: String? = nil,
		lastMainDoc: String? = nil,
		externalContactIds: [String]? = nil,
		internalContactIds: [String]? = nil,
		dateClose: Int? = nil,
		pdfModel: String? = nil,
		signedStatusCode: String? = nil,
		linkedObjectsIds: [String: [String: String]]? = nil,
		id: String = "",
		entityId: String? = nil,
		statusCode: String = "",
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
		self.lines = lines
		self.contractId = contractId
		self.projectId = projectId
		self.dateStart = dateStart
		self.dateEnd = dateEnd
		self.durationSeconds = durationSeconds
		self.description = description
		self.customerRef = customerRef
		self.lastMainDoc = lastMainDoc
		self.externalContactIds = externalContactIds
		self.internalContactIds = internalContactIds
		self.dateClose = dateClose
		self.pdfModel = pdfModel
		self.signedStatusCode = signedStatusCode
		self.linkedObjectsIds = linkedObjectsIds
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
			self.thirdPartyId = try container.decode(MultiType.self, forKey: .thirdPartyId).stringValue
			self.ref = try container.decode(MultiType.self, forKey: .ref).stringValue
			self.lines = try container.decodeIfPresent([DolibarrInterventionLine].self, forKey: .lines) ?? []
			self.contractId = try container.decodeIdIfPresent(forKey: .contractId)
			self.projectId = try container.decodeIdIfPresent(forKey: .projectId)
			self.dateStart = try container.decodeTimestampIfPresent(forKey: .dateStart)
			self.dateEnd = try container.decodeTimestampIfPresent(forKey: .dateEnd)
			self.durationSeconds = try container.decodeNonEmptyStringIfPresent(forKey: .durationSeconds)
			self.description = try container.decodeIfPresent(MultiType.self, forKey: .description)?.stringValue
			self.customerRef = try container.decodeIfPresent(MultiType.self, forKey: .customerRef)?.stringValue
			self.lastMainDoc = try container.decodeIfPresent(MultiType.self, forKey: .lastMainDoc)?.stringValue
			self.externalContactIds = try Self.contactIds(in: container, forKey: .externalContactIds)
			self.internalContactIds = try Self.contactIds(in: container, forKey: .internalContactIds)
			self.dateClose = try container.decodeTimestampIfPresent(forKey: .dateClose)
			self.pdfModel = try container.decodeNonEmptyStringIfPresent(forKey: .pdfModel)
			self.signedStatusCode = try container.decodeNonEmptyStringIfPresent(forKey: .signedStatusCode)
			// An empty array when there are no linked objects
			self.linkedObjectsIds = try? container.decodeIfPresent([String: [String: String]].self, forKey: .linkedObjectsIds)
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

	public init(copying source: DolibarrIntervention) {
		self.thirdPartyId = source.thirdPartyId
		self.ref = source.ref
		self.lines = source.lines.map { DolibarrInterventionLine(copying: $0) }
		self.contractId = source.contractId
		self.projectId = source.projectId
		self.dateStart = source.dateStart
		self.dateEnd = source.dateEnd
		self.durationSeconds = source.durationSeconds
		self.description = source.description
		self.customerRef = source.customerRef
		self.lastMainDoc = source.lastMainDoc
		self.externalContactIds = source.externalContactIds
		self.internalContactIds = source.internalContactIds
		self.dateClose = source.dateClose
		self.pdfModel = source.pdfModel
		self.signedStatusCode = source.signedStatusCode
		self.linkedObjectsIds = source.linkedObjectsIds
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrIntervention) {
		self.thirdPartyId = source.thirdPartyId
		self.ref = source.ref
		self.lines = source.lines.map { DolibarrInterventionLine(copying: $0) }
		self.contractId = source.contractId
		self.projectId = source.projectId
		self.dateStart = source.dateStart
		self.dateEnd = source.dateEnd
		self.durationSeconds = source.durationSeconds
		self.description = source.description
		self.customerRef = source.customerRef
		self.lastMainDoc = source.lastMainDoc
		self.externalContactIds = source.externalContactIds
		self.internalContactIds = source.internalContactIds
		self.dateClose = source.dateClose
		self.pdfModel = source.pdfModel
		self.signedStatusCode = source.signedStatusCode
		self.linkedObjectsIds = source.linkedObjectsIds
		super.copy(source)
	}

	/// Decodes contact IDs returned as an array of IDs, or read from the `id` of each contact with `contact_list=0`.
	private static func contactIds(in container: KeyedDecodingContainer<CodingKeys>, forKey key: CodingKeys) throws -> [String]? {
		if let contacts = try? container.decodeIfPresent([[String: MultiType]].self, forKey: key) {
			return contacts.compactMap { $0["id"]?.stringValue }
		}
		return try container.decodeIfPresent([MultiType].self, forKey: key)?.map(\.stringValue)
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(thirdPartyId)
		hasher.combine(ref)
		hasher.combine(lines)
		hasher.combine(optional: contractId)
		hasher.combine(optional: projectId)
		hasher.combine(optional: dateStart)
		hasher.combine(optional: dateEnd)
		hasher.combine(optional: durationSeconds)
		hasher.combine(optional: description)
		hasher.combine(optional: customerRef)
		hasher.combine(optional: lastMainDoc)
		hasher.combine(optional: externalContactIds)
		hasher.combine(optional: internalContactIds)
		hasher.combine(optional: dateClose)
		hasher.combine(optional: pdfModel)
		hasher.combine(optional: signedStatusCode)
		hasher.combine(optional: linkedObjectsIds)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrIntervention else { return false }
		return thirdPartyId == other.thirdPartyId
		&& ref == other.ref
		&& lines == other.lines
		&& contractId == other.contractId
		&& projectId == other.projectId
		&& dateStart == other.dateStart
		&& dateEnd == other.dateEnd
		&& durationSeconds == other.durationSeconds
		&& description == other.description
		&& customerRef == other.customerRef
		&& lastMainDoc == other.lastMainDoc
		&& externalContactIds == other.externalContactIds
		&& internalContactIds == other.internalContactIds
		&& dateClose == other.dateClose
		&& pdfModel == other.pdfModel
		&& signedStatusCode == other.signedStatusCode
		&& linkedObjectsIds == other.linkedObjectsIds
		&& super.isEqual(to: other)
	}

	/// Encodes the create and update body
	///
	/// Leaves out ``lines``: Dolibarr ignores them in the body, and they are written with the intervention's own line routes.
	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotEmpty(thirdPartyId, forKey: .thirdPartyId)
		try container.encodeIfNotEmpty(ref, forKey: .ref)
		try container.encodeIfPresentAndNotEmpty(contractId, forKey: .contractId)
		try container.encodeIfPresent(projectId, forKey: .projectId)
		try container.encodeIfPresentAndNotZero(dateStart, forKey: .dateStart)
		try container.encodeIfPresentAndNotZero(dateEnd, forKey: .dateEnd)
		try container.encodeIfPresent(durationSeconds, forKey: .durationSeconds)
		try container.encodeIfPresent(description, forKey: .description)
		try container.encodeIfPresent(customerRef, forKey: .customerRef)
		try container.encodeIfPresent(lastMainDoc, forKey: .lastMainDoc)
		try container.encodeIfPresentAndNotZero(dateClose, forKey: .dateClose)
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		try super.encode(to: encoder)
	}

}
