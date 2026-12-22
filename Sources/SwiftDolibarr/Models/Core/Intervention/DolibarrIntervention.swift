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
	public var clientRef: String?

	/// Intervention last generated main document path
	///
	/// - Mapped Dolibarr property: **last_main_doc**
	public var lastMainDoc: String?

	/// Intervention external contact IDs
	///
	/// - Mapped Dolibarr property: **contacts_ids**
	///
	/// - Note: Dolibarr returns contact IDs by default, decoded as dictionaries with only an `id`,
	/// and all the contact properties with `contact_list=0`.
	public var externalContactIds: [[String: MultiType]]?

	/// Intervention internal contact IDs
	///
	/// - Mapped Dolibarr property: **contacts_ids_internal**
	///
	/// - Note: Dolibarr returns contact IDs by default, decoded as dictionaries with only an `id`,
	/// and all the contact properties with `contact_list=0`.
	public var internalContactIds: [[String: MultiType]]?

	/// Intervention creation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **datec**
	public var dateCreate: Int?

	/// Intervention modification date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **datem**
	public var dateModify: Int?

	/// Intervention validation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **datev**
	public var dateValidate: Int?

    /// Intervention closed date (Unix timestamp)
    ///
    /// - Mapped Dolibarr property: **datet**
    public var dateClose: Int?

    /// Intervention creator user ID
    ///
    /// - Mapped Dolibarr property: **user_author_id**
    @available(*, deprecated, message: "Use createdByUserId to read it: it works on every object and Dolibarr version")
    public var userCreateId: String? {
        get { storedUserCreateId }
        set { storedUserCreateId = newValue }
    }

    /// Storage of the deprecated ``userCreateId``, for use in the package without warnings
    var storedUserCreateId: String?

    /// Intervention last modifier user ID
    ///
    /// - Mapped Dolibarr property: **user_modification_id**
    @available(*, deprecated, message: "Use modifiedByUserId to read it: it works on every object and Dolibarr version")
    public var userModifyId: String? {
        get { storedUserModifyId }
        set { storedUserModifyId = newValue }
    }

    /// Storage of the deprecated ``userModifyId``, for use in the package without warnings
    var storedUserModifyId: String?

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

	/// ID of the user who created the intervention
	override public var createdByUserId: String? {
		super.createdByUserId ?? Self.userId(storedUserCreateId)
	}

	/// ID of the user who last modified the intervention
	override public var modifiedByUserId: String? {
		super.modifiedByUserId ?? Self.userId(storedUserModifyId)
	}

	/// Associated intervention status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.interventions.first(where: { $0.code == statusCode }) else { return .unknown }
		return status
	}

	/// Intervention creation date
	override public var dateCreated: Date? {
		Self.date(from: dateCreate) ?? super.dateCreated
	}

	/// Intervention modification date
	override public var dateModified: Date? {
		Self.date(from: dateModify) ?? super.dateModified
	}

	/// Intervention validation date
	override public var dateValidated: Date? {
		Self.date(from: dateValidate) ?? super.dateValidated
	}

    /// Intervention closed date
    public var dateClosed: Date? {
        guard let dateClose else { return nil }
        return Date(timeIntervalSince1970: TimeInterval(dateClose))
    }

	/// Intervention start date
	public var dateStarted: Date? {
		guard let dateStart else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dateStart))
	}

	/// Intervention end date
	public var dateEnded: Date? {
		guard let dateEnd else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dateEnd))
	}

	/// Intervention duration as a `Duration`
	public var duration: Duration? {
		guard let durationSeconds, let seconds = Double(durationSeconds) else { return nil }
		return .seconds(seconds)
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
		case clientRef = "ref_client"
		case lastMainDoc = "last_main_doc"
		case lines
		case externalContactIds = "contacts_ids"
		case internalContactIds = "contacts_ids_internal"
		case dateCreate = "datec"
		case dateModify = "datem"
		case dateValidate = "datev"
        case dateClose = "datet"
        case userCreateId = "user_author_id"
        case userModifyId = "user_modification_id"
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
		clientRef: String? = nil,
		lastMainDoc: String? = nil,
		externalContactIds: [[String: MultiType]]? = nil,
		internalContactIds: [[String: MultiType]]? = nil,
		dateCreate: Int? = nil,
		dateModify: Int? = nil,
		dateValidate: Int? = nil,
		dateClose: Int? = nil,
		userCreateId: String? = nil,
		userModifyId: String? = nil,
		pdfModel: String? = nil,
		signedStatusCode: String? = nil,
		linkedObjectsIds: [String: [String: String]]? = nil,
		id: String = "",
		statusCode: String = "",
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil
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
		self.clientRef = clientRef
		self.lastMainDoc = lastMainDoc
		self.externalContactIds = externalContactIds
		self.internalContactIds = internalContactIds
		self.dateCreate = dateCreate
		self.dateModify = dateModify
		self.dateValidate = dateValidate
        self.dateClose = dateClose
        self.storedUserCreateId = userCreateId
        self.storedUserModifyId = userModifyId
		self.pdfModel = pdfModel
		self.signedStatusCode = signedStatusCode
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
			self.thirdPartyId = try container.decode(MultiType.self, forKey: .thirdPartyId).stringValue
			self.ref = try container.decode(MultiType.self, forKey: .ref).stringValue
			self.lines = try container.decode([DolibarrInterventionLine].self, forKey: .lines)
			self.contractId = try container.decodeIdIfPresent(forKey: .contractId)
			self.projectId = try container.decodeIdIfPresent(forKey: .projectId)
			self.dateStart = try container.decodeTimestampIfPresent(forKey: .dateStart)
			self.dateEnd = try container.decodeTimestampIfPresent(forKey: .dateEnd)
			self.durationSeconds = try container.decodeNonEmptyStringIfPresent(forKey: .durationSeconds)
			self.description = try container.decodeIfPresent(String.self, forKey: .description)
			self.clientRef = try container.decodeIfPresent(String.self, forKey: .clientRef)
			self.lastMainDoc = try container.decodeIfPresent(String.self, forKey: .lastMainDoc)
			self.externalContactIds = try Self.contacts(in: container, forKey: .externalContactIds)
			self.internalContactIds = try Self.contacts(in: container, forKey: .internalContactIds)
			self.dateCreate = try container.decodeTimestampIfPresent(forKey: .dateCreate)
			self.dateModify = try container.decodeTimestampIfPresent(forKey: .dateModify)
            self.dateValidate = try container.decodeTimestampIfPresent(forKey: .dateValidate)
            self.dateClose = try container.decodeTimestampIfPresent(forKey: .dateClose)
            self.storedUserCreateId = try container.decodeIdIfPresent(forKey: .userCreateId)
            self.storedUserModifyId = try container.decodeIdIfPresent(forKey: .userModifyId)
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
        self.lines = source.lines
        self.contractId = source.contractId
        self.projectId = source.projectId
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.durationSeconds = source.durationSeconds
        self.description = source.description
        self.clientRef = source.clientRef
        self.lastMainDoc = source.lastMainDoc
        self.externalContactIds = source.externalContactIds
        self.internalContactIds = source.internalContactIds
        self.dateCreate = source.dateCreate
        self.dateModify = source.dateModify
        self.dateValidate = source.dateValidate
        self.dateClose = source.dateClose
        self.storedUserCreateId = source.storedUserCreateId
        self.storedUserModifyId = source.storedUserModifyId
        self.pdfModel = source.pdfModel
        self.signedStatusCode = source.signedStatusCode
        self.linkedObjectsIds = source.linkedObjectsIds
        super.init(copying: source)
    }

    // MARK: - Methids

    public func copy(_ source: DolibarrIntervention) {
        self.thirdPartyId = source.thirdPartyId
        self.ref = source.ref
        self.lines = source.lines
        self.contractId = source.contractId
        self.projectId = source.projectId
        self.dateStart = source.dateStart
        self.dateEnd = source.dateEnd
        self.durationSeconds = source.durationSeconds
        self.description = source.description
        self.clientRef = source.clientRef
        self.lastMainDoc = source.lastMainDoc
        self.externalContactIds = source.externalContactIds
        self.internalContactIds = source.internalContactIds
        self.dateCreate = source.dateCreate
        self.dateModify = source.dateModify
        self.dateValidate = source.dateValidate
        self.dateClose = source.dateClose
        self.storedUserCreateId = source.storedUserCreateId
        self.storedUserModifyId = source.storedUserModifyId
        self.pdfModel = source.pdfModel
        self.signedStatusCode = source.signedStatusCode
        self.linkedObjectsIds = source.linkedObjectsIds
        super.copy(source)
    }

	/// Decodes contacts returned as dictionaries, or as an array of IDs, each decoded as a dictionary with only an `id`.
	private static func contacts(
		in container: KeyedDecodingContainer<CodingKeys>,
		forKey key: CodingKeys
	) throws -> [[String: MultiType]]? {
		if let contacts = try? container.decodeIfPresent([[String: MultiType]].self, forKey: key) {
			return contacts
		}
		return try container.decodeIfPresent([MultiType].self, forKey: key)?.map { ["id": $0] }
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
		hasher.combine(optional: clientRef)
		hasher.combine(optional: lastMainDoc)
		hasher.combine(optional: externalContactIds)
		hasher.combine(optional: internalContactIds)
		hasher.combine(optional: dateCreate)
		hasher.combine(optional: dateModify)
		hasher.combine(optional: dateValidate)
        hasher.combine(optional: dateClose)
        hasher.combine(optional: storedUserCreateId)
        hasher.combine(optional: storedUserModifyId)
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
		&& clientRef == other.clientRef
		&& lastMainDoc == other.lastMainDoc
		&& externalContactIds == other.externalContactIds
		&& internalContactIds == other.internalContactIds
		&& dateCreate == other.dateCreate
		&& dateModify == other.dateModify
		&& dateValidate == other.dateValidate
		&& dateClose == other.dateClose
		&& storedUserCreateId == other.storedUserCreateId
		&& storedUserModifyId == other.storedUserModifyId
		&& pdfModel == other.pdfModel
		&& signedStatusCode == other.signedStatusCode
		&& linkedObjectsIds == other.linkedObjectsIds
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotEmpty(thirdPartyId, forKey: .thirdPartyId)
		try container.encodeIfNotEmpty(ref, forKey: .ref)
		try container.encodeIfPresent(contractId, forKey: .contractId)
		try container.encodeIfPresent(projectId, forKey: .projectId)
		try container.encodeIfPresent(dateStart, forKey: .dateStart)
		try container.encodeIfPresent(dateEnd, forKey: .dateEnd)
		try container.encodeIfPresent(durationSeconds, forKey: .durationSeconds)
		try container.encodeIfPresent(description, forKey: .description)
		try container.encodeIfPresent(clientRef, forKey: .clientRef)
		try container.encodeIfPresent(lastMainDoc, forKey: .lastMainDoc)
		try container.encodeIfPresent(dateCreate, forKey: .dateCreate)
		try container.encodeIfPresent(dateModify, forKey: .dateModify)
		try container.encodeIfPresent(dateValidate, forKey: .dateValidate)
        try container.encodeIfPresent(dateClose, forKey: .dateClose)
        try container.encodeIfPresent(storedUserCreateId, forKey: .userCreateId)
        try container.encodeIfPresent(storedUserModifyId, forKey: .userModifyId)
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		try super.encode(to: encoder)
	}

}
