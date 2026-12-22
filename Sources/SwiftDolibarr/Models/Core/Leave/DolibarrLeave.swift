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
//  DolibarrLeave.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr leave request.
///
/// Maps to the Dolibarr `Holiday` object and its `/holidays` REST API endpoint, available from Dolibarr v23.
/// A leave request covers the days from ``dateStart`` to ``dateEnd`` for the employee ``userId``,
/// with a leave type (``typeId``, see ``DolibarrLeaveType``) and an approver (``approverId``).
///
/// ## Overview
///
/// A leave request goes through the ``status`` values of ``DolibarrObjectStatus/leaves``:
/// draft, awaiting approval (validated), then approved, refused or canceled.
/// The first and last days can be half days, see ``halfDayCode``, ``startsInAfternoon`` and ``endsInMorning``.
///
/// ## Writing leave requests
///
/// The encoded body is used to create and modify a leave request:
/// - `POST /holidays` requires ``userId`` (`fk_user`), ``dateStart`` (`date_debut`) and ``dateEnd`` (`date_fin`).
///   Send ``typeId`` (`fk_type`) and ``approverId`` (`fk_validator`) too: Dolibarr v25+ requires them,
///   and v23 and v24 create a request that can't be approved without them.
///   Dolibarr gives the request a provisional reference, replaced by the final ``ref`` on validation.
///   The request must be for the API user, or for a user of their hierarchy without the `writeall` right.
/// - `PUT /holidays/{id}` only modifies a draft, and only saves ``description``, the dates and ``halfDayCode``:
///   the employee and the leave type can't be changed. ``approverId`` is only sent when creating, as Dolibarr refuses it on update.
/// - `DELETE /holidays/{id}` has no body, and only deletes a draft, canceled or refused request.
///
/// Dolibarr stores days only: send the dates at midnight, in the time zone of the Dolibarr server.
/// Dolibarr v25+ also checks the request against the user's other leave requests and working days,
/// which Dolibarr v23 and v24 don't do.
///
/// The ``ref``, the status and the workflow fields (approval, refusal and cancellation dates and users) are never encoded:
/// Dolibarr refuses them in the body, and they change through the `validate`, `approve`, `refuse`, `cancel` and `reopen` routes.
/// `POST /holidays/{id}/refuse` requires a reason, see ``DolibarrLeaveRefusal``.
///
/// - Note: Requires the **Holiday (Leave request)** module to be activated in Dolibarr v23 or later.
/// - SeeAlso: ``DolibarrLeaveType``
/// - SeeAlso: ``DolibarrLeaveRefusal``
/// - SeeAlso: ``DolibarrPublicHoliday``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrLeave: CommonBusinessObject {

	// MARK: - Properties

	/// Leave request reference, provisional until the request is validated (read-only)
	public var ref: String

	/// ID of the employee taking the leave
	///
	/// - Mapped Dolibarr property: **fk_user**
	public var userId: String

	/// Leave type ID, see ``DolibarrLeaveType``
	///
	/// - Mapped Dolibarr property: **fk_type**
	public var typeId: String?

	/// ID of the user who must approve the leave request, only sent when creating it
	///
	/// The user's ``DolibarrUser/holidayValidatorId`` is the default approver, or else their ``DolibarrUser/supervisorId``.
	///
	/// - Mapped Dolibarr property: **fk_validator**
	public var approverId: String?

	/// Leave request description
	public var description: String?

	/// First day of leave (Unix timestamp, midnight in the server time zone)
	///
	/// - Mapped Dolibarr property: **date_debut**
	public var dateStart: Int

	/// Last day of leave (Unix timestamp, midnight in the server time zone)
	///
	/// - Mapped Dolibarr property: **date_fin**
	public var dateEnd: Int

	/// Half day code of the first and last days
	///
	/// - `"0"`: full days
	/// - `"-1"`: starts in the afternoon
	/// - `"1"`: ends in the morning
	/// - `"2"`: starts in the afternoon and ends in the morning
	///
	/// - Mapped Dolibarr property: **halfday**
	public var halfDayCode: String

	/// First day of leave at midnight GMT (Unix timestamp, read-only)
	///
	/// - Mapped Dolibarr property: **date_debut_gmt**
	public var dateStartGMT: Int?

	/// Last day of leave at midnight GMT (Unix timestamp, read-only)
	///
	/// - Mapped Dolibarr property: **date_fin_gmt**
	public var dateEndGMT: Int?

	/// Approval date (Unix timestamp, read-only)
	///
	/// - Mapped Dolibarr property: **date_approval**
	public var dateApprove: Int?

	/// Refusal date (Unix timestamp, read-only)
	///
	/// - Mapped Dolibarr property: **date_refuse**
	public var dateRefuse: Int?

	/// Cancellation date (Unix timestamp, read-only)
	///
	/// - Mapped Dolibarr property: **date_cancel**
	public var dateCancel: Int?

	/// ID of the user who created the leave request (read-only)
	///
	/// - Mapped Dolibarr property: **fk_user_create**
	@available(*, deprecated, message: "Use createdByUserId to read it: it works on every object and Dolibarr version")
	public var userCreateId: String? {
		get { storedUserCreateId }
		set { storedUserCreateId = newValue }
	}

	/// Storage of the deprecated ``userCreateId``, for use in the package without warnings
	var storedUserCreateId: String?

	/// ID of the user who approved the leave request (read-only)
	///
	/// - Mapped Dolibarr property: **fk_user_approve**
	public var userApprovedById: String?

	/// ID of the user who refused the leave request (read-only)
	///
	/// - Mapped Dolibarr property: **fk_user_refuse**
	public var userRefusedById: String?

	/// ID of the user who canceled the leave request (read-only)
	///
	/// - Mapped Dolibarr property: **fk_user_cancel**
	public var userCanceledById: String?

	/// Reason for the refusal (read-only)
	///
	/// - Mapped Dolibarr property: **detail_refuse**
	public var detailRefused: String?

	// Computed

	/// ID of the user who created the leave request
	override public var createdByUserId: String? {
		Self.userId(storedUserCreateId) ?? super.createdByUserId
	}

	/// First day of leave
	public var dateStarted: Date {
		Date(timeIntervalSince1970: TimeInterval(dateStart))
	}

	/// Last day of leave
	public var dateEnded: Date {
		Date(timeIntervalSince1970: TimeInterval(dateEnd))
	}

	/// Approval date
	public var dateApproved: Date? {
		Self.date(from: dateApprove)
	}

	/// Refusal date
	public var dateRefused: Date? {
		Self.date(from: dateRefuse)
	}

	/// Cancellation date
	public var dateCanceled: Date? {
		Self.date(from: dateCancel)
	}

	/// Whether the leave starts in the afternoon of the first day
	public var startsInAfternoon: Bool {
		halfDayCode == "-1" || halfDayCode == "2"
	}

	/// Whether the leave ends in the morning of the last day
	public var endsInMorning: Bool {
		halfDayCode == "1" || halfDayCode == "2"
	}

	/// Associated leave request status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.leaves.first(where: { $0.code == statusCode }) else {
			return .unknown
		}
		return status
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case ref
		case userId = "fk_user"
		case typeId = "fk_type"
		case approverId = "fk_validator"
		case description
		case dateStart = "date_debut"
		case dateEnd = "date_fin"
		case halfDayCode = "halfday"
		case dateStartGMT = "date_debut_gmt"
		case dateEndGMT = "date_fin_gmt"
		case dateApprove = "date_approval"
		case dateRefuse = "date_refuse"
		case dateCancel = "date_cancel"
		case userCreateId = "fk_user_create"
		case userApprovedById = "fk_user_approve"
		case userRefusedById = "fk_user_refuse"
		case userCanceledById = "fk_user_cancel"
		case detailRefused = "detail_refuse"
	}

	// MARK: - Inits

	public init(
		ref: String = "",
		userId: String = "",
		typeId: String? = nil,
		approverId: String? = nil,
		description: String? = nil,
		dateStart: Int = 0,
		dateEnd: Int = 0,
		halfDayCode: String = "0",
		dateStartGMT: Int? = nil,
		dateEndGMT: Int? = nil,
		dateApprove: Int? = nil,
		dateRefuse: Int? = nil,
		dateCancel: Int? = nil,
		userCreateId: String? = nil,
		userApprovedById: String? = nil,
		userRefusedById: String? = nil,
		userCanceledById: String? = nil,
		detailRefused: String? = nil,
		id: String = "",
		statusCode: String = "",
		entityId: String? = nil,
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil
	) {
		self.ref = ref
		self.userId = userId
		self.typeId = typeId
		self.approverId = approverId
		self.description = description
		self.dateStart = dateStart
		self.dateEnd = dateEnd
		self.halfDayCode = halfDayCode
		self.dateStartGMT = dateStartGMT
		self.dateEndGMT = dateEndGMT
		self.dateApprove = dateApprove
		self.dateRefuse = dateRefuse
		self.dateCancel = dateCancel
		self.storedUserCreateId = userCreateId
		self.userApprovedById = userApprovedById
		self.userRefusedById = userRefusedById
		self.userCanceledById = userCanceledById
		self.detailRefused = detailRefused
		super.init(
			id: id,
			statusCode: statusCode,
			entityId: entityId,
			arrayOptions: arrayOptions,
			notePublic: notePublic,
			notePrivate: notePrivate
		)
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.ref = try container.decodeIfPresent(MultiType.self, forKey: .ref)?.stringValue ?? ""
			self.userId = try container.decodeIdIfPresent(forKey: .userId) ?? ""
			self.typeId = try container.decodeIdIfPresent(forKey: .typeId)
			self.approverId = try container.decodeIdIfPresent(forKey: .approverId)
			self.description = try container.decodeIfPresent(String.self, forKey: .description)
			self.dateStart = try container.decodeTimestampIfPresent(forKey: .dateStart) ?? 0
			self.dateEnd = try container.decodeTimestampIfPresent(forKey: .dateEnd) ?? 0
			let halfDayCode = try container.decodeIfPresent(MultiType.self, forKey: .halfDayCode)?.stringValue ?? ""
			self.halfDayCode = halfDayCode.isEmpty ? "0" : halfDayCode
			self.dateStartGMT = try container.decodeTimestampIfPresent(forKey: .dateStartGMT)
			self.dateEndGMT = try container.decodeTimestampIfPresent(forKey: .dateEndGMT)
			self.dateApprove = try container.decodeTimestampIfPresent(forKey: .dateApprove)
			self.dateRefuse = try container.decodeTimestampIfPresent(forKey: .dateRefuse)
			self.dateCancel = try container.decodeTimestampIfPresent(forKey: .dateCancel)
			self.storedUserCreateId = try container.decodeIdIfPresent(forKey: .userCreateId)
			self.userApprovedById = try container.decodeIdIfPresent(forKey: .userApprovedById)
			self.userRefusedById = try container.decodeIdIfPresent(forKey: .userRefusedById)
			self.userCanceledById = try container.decodeIdIfPresent(forKey: .userCanceledById)
			let detailRefused = try container.decodeIfPresent(String.self, forKey: .detailRefused)
			self.detailRefused = detailRefused?.isEmpty == false ? detailRefused : nil
			try super.init(from: decoder)
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decoded", level: .info, category: .api)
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

	public init(copying source: DolibarrLeave) {
		self.ref = source.ref
		self.userId = source.userId
		self.typeId = source.typeId
		self.approverId = source.approverId
		self.description = source.description
		self.dateStart = source.dateStart
		self.dateEnd = source.dateEnd
		self.halfDayCode = source.halfDayCode
		self.dateStartGMT = source.dateStartGMT
		self.dateEndGMT = source.dateEndGMT
		self.dateApprove = source.dateApprove
		self.dateRefuse = source.dateRefuse
		self.dateCancel = source.dateCancel
		self.storedUserCreateId = source.storedUserCreateId
		self.userApprovedById = source.userApprovedById
		self.userRefusedById = source.userRefusedById
		self.userCanceledById = source.userCanceledById
		self.detailRefused = source.detailRefused
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrLeave) {
		self.ref = source.ref
		self.userId = source.userId
		self.typeId = source.typeId
		self.approverId = source.approverId
		self.description = source.description
		self.dateStart = source.dateStart
		self.dateEnd = source.dateEnd
		self.halfDayCode = source.halfDayCode
		self.dateStartGMT = source.dateStartGMT
		self.dateEndGMT = source.dateEndGMT
		self.dateApprove = source.dateApprove
		self.dateRefuse = source.dateRefuse
		self.dateCancel = source.dateCancel
		self.storedUserCreateId = source.storedUserCreateId
		self.userApprovedById = source.userApprovedById
		self.userRefusedById = source.userRefusedById
		self.userCanceledById = source.userCanceledById
		self.detailRefused = source.detailRefused
		super.copy(source)
	}

	/// Half day code for a leave that starts in the afternoon of its first day, ends in the morning of its last day, or both
	///
	/// - Parameters:
	///   - startsInAfternoon: The first day is an afternoon only
	///   - endsInMorning: The last day is a morning only
	/// - Returns: The ``halfDayCode`` value: `"0"`, `"-1"`, `"1"` or `"2"`
	public static func halfDayCode(startsInAfternoon: Bool, endsInMorning: Bool) -> String {
		switch (startsInAfternoon, endsInMorning) {
		case (false, false):
			return "0"
		case (true, false):
			return "-1"
		case (false, true):
			return "1"
		case (true, true):
			return "2"
		}
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(ref)
		hasher.combine(userId)
		hasher.combine(optional: typeId)
		hasher.combine(optional: approverId)
		hasher.combine(optional: description)
		hasher.combine(dateStart)
		hasher.combine(dateEnd)
		hasher.combine(halfDayCode)
		hasher.combine(optional: dateStartGMT)
		hasher.combine(optional: dateEndGMT)
		hasher.combine(optional: dateApprove)
		hasher.combine(optional: dateRefuse)
		hasher.combine(optional: dateCancel)
		hasher.combine(optional: storedUserCreateId)
		hasher.combine(optional: userApprovedById)
		hasher.combine(optional: userRefusedById)
		hasher.combine(optional: userCanceledById)
		hasher.combine(optional: detailRefused)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrLeave else { return false }
		return ref == other.ref
		&& userId == other.userId
		&& typeId == other.typeId
		&& approverId == other.approverId
		&& description == other.description
		&& dateStart == other.dateStart
		&& dateEnd == other.dateEnd
		&& halfDayCode == other.halfDayCode
		&& dateStartGMT == other.dateStartGMT
		&& dateEndGMT == other.dateEndGMT
		&& dateApprove == other.dateApprove
		&& dateRefuse == other.dateRefuse
		&& dateCancel == other.dateCancel
		&& storedUserCreateId == other.storedUserCreateId
		&& userApprovedById == other.userApprovedById
		&& userRefusedById == other.userRefusedById
		&& userCanceledById == other.userCanceledById
		&& detailRefused == other.detailRefused
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotEmpty(userId, forKey: .userId)
		try container.encodeIfPresentAndNotEmpty(typeId, forKey: .typeId)
		// Dolibarr refuses the approver on update: only sent when creating
		if id.isEmpty {
			try container.encodeIfPresentAndNotEmpty(approverId, forKey: .approverId)
		}
		try container.encodeIfPresent(description, forKey: .description)
		try container.encodeIfNotZero(dateStart, forKey: .dateStart)
		try container.encodeIfNotZero(dateEnd, forKey: .dateEnd)
		try container.encodeIfNotEmpty(halfDayCode, forKey: .halfDayCode)
		try super.encode(to: encoder)
	}

}
