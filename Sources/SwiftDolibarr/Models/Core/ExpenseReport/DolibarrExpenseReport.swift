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
//  DolibarrExpenseReport.swift
//  SwiftDolibarr
//
//  Created by William Mead on 27/05/2025.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr expense report object.
///
/// Maps to the Dolibarr `/expensereports` REST API endpoint. Tracks employee
/// expenses through a validation and approval workflow.
///
/// ## Overview
///
/// Each expense report has a ``status``, an array of ``DolibarrExpenseReportLine`` items,
/// date range, totals, and references to author, validator, and approver users.
///
/// - Note: Requires the **Expensereport** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrExpenseReportLine``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrExpenseReport: CommonBusinessObject {

	// MARK: - Properties

	// Required

	/// Expense report lines
	public var lines: [DolibarrExpenseReportLine]

	/// Expense report reference
	public var ref: String

	/// Expense report start date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_debut**
	public var dateStart: Int

	/// Expense report end date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_fin**
	public var dateEnd: Int

	/// Expense report beneficiary user ID (the person who incurred the expenses)
	///
	/// - Mapped Dolibarr property: **fk_user_author**
	public var userBeneficiaryId: String

	/// Expense report paid status
	public var paid: String

	/// Expense report total amount excluding tax
	///
	/// - Mapped Dolibarr property: **total_ht**
	public var totalExclTax: String

	/// Expense report total tax amount
	///
	/// - Mapped Dolibarr property: **total_tva**
	public var totalTax: String

	/// Expense report total amount including tax
	///
	/// - Mapped Dolibarr property: **total_ttc**
	public var totalInclTax: String

	// Optional

	/// Expense report approval date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_approve**
	public var dateApprove: Int?

	/// Expense report refusal date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_refuse**
	public var dateRefuse: Int?

	/// Expense report cancellation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_cancel**
	public var dateCancel: Int?

	/// Expense report validator user ID
	///
	/// - Mapped Dolibarr property: **fk_user_validator**
	public var userValidatorId: String?

	/// Expense report approver user ID
	///
	/// - Mapped Dolibarr property: **fk_user_approve**
	public var userApprovedById: String?

	/// Expense report canceler user ID
	///
	/// - Mapped Dolibarr property: **fk_user_cancel**
	public var userCanceledById: String?

	/// Expense report refuser user ID
	///
	/// - Mapped Dolibarr property: **fk_user_refuse**
	public var userRefusedById: String?

	/// Expense report cancellation detail
	///
	/// - Mapped Dolibarr property: **detail_cancel**
	public var detailCanceled: String?

	/// Expense report refusal detail
	///
	/// - Mapped Dolibarr property: **detail_refuse**
	public var detailRefused: String?

	// Computed

	/// Expense report start date
	public var dateStarted: Date {
		Date(timeIntervalSince1970: TimeInterval(dateStart))
	}

	/// Expense report end date
	public var dateEnded: Date {
		Date(timeIntervalSince1970: TimeInterval(dateEnd))
	}

	/// Expense report approval date
	public var dateApproved: Date? {
		Self.date(from: dateApprove)
	}

	/// Expense report refusal date
	public var dateRefused: Date? {
		Self.date(from: dateRefuse)
	}

	/// Expense report cancellation date
	public var dateCanceled: Date? {
		Self.date(from: dateCancel)
	}

	/// Expense report total amount excluding tax as a number, `0` when the value can't be parsed
	public var totalExclTaxValue: Double {
		Double(totalExclTax) ?? 0
	}

	/// Expense report total tax amount as a number, `0` when the value can't be parsed
	public var totalTaxValue: Double {
		Double(totalTax) ?? 0
	}

	/// Expense report total amount including tax as a number, `0` when the value can't be parsed
	public var totalInclTaxValue: Double {
		Double(totalInclTax) ?? 0
	}

	/// Associated expense report status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.expenseReports.first(where: { $0.code == statusCode }) else {
			return .unknown
		}
		return status
	}

	// Deprecated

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
		case ref
		case dateStart = "date_debut"
		case dateEnd = "date_fin"
		case dateApprove = "date_approve"
		case dateRefuse = "date_refuse"
		case dateCancel = "date_cancel"
		case userBeneficiaryId = "fk_user_author"
		case userValidatorId = "fk_user_validator"
		case userApprovedById = "fk_user_approve"
		case userCanceledById = "fk_user_cancel"
		case userRefusedById = "fk_user_refuse"
		case detailCanceled = "detail_cancel"
		case detailRefused = "detail_refuse"
		case paid
		case totalExclTax = "total_ht"
		case totalTax = "total_tva"
		case totalInclTax = "total_ttc"
		case lines
	}

	// MARK: - Inits

	public init(
		ref: String = "",
		dateStart: Int = 0,
		dateEnd: Int = 0,
		dateApprove: Int? = nil,
		dateRefuse: Int? = nil,
		dateCancel: Int? = nil,
		userBeneficiaryId: String = "",
		userValidatorId: String? = nil,
		userApprovedById: String? = nil,
		userCanceledById: String? = nil,
		userRefusedById: String? = nil,
		detailCanceled: String? = nil,
		detailRefused: String? = nil,
		paid: String = "",
		totalExclTax: String = "",
		totalTax: String = "",
		totalInclTax: String = "",
		lines: [DolibarrExpenseReportLine] = [],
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
		self.ref = ref
		self.dateStart = dateStart
		self.dateEnd = dateEnd
		self.dateApprove = dateApprove
		self.dateRefuse = dateRefuse
		self.dateCancel = dateCancel
		self.userBeneficiaryId = userBeneficiaryId
		self.userValidatorId = userValidatorId
		self.userApprovedById = userApprovedById
		self.userCanceledById = userCanceledById
		self.userRefusedById = userRefusedById
		self.detailCanceled = detailCanceled
		self.detailRefused = detailRefused
		self.paid = paid
		self.totalExclTax = totalExclTax
		self.totalTax = totalTax
		self.totalInclTax = totalInclTax
		self.lines = lines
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
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.ref = try container.decode(MultiType.self, forKey: .ref).stringValue
			self.dateStart = try container.decodeTimestampIfPresent(forKey: .dateStart) ?? 0
			self.dateEnd = try container.decodeTimestampIfPresent(forKey: .dateEnd) ?? 0
			self.dateApprove = try container.decodeTimestampIfPresent(forKey: .dateApprove)
			self.dateRefuse = try container.decodeTimestampIfPresent(forKey: .dateRefuse)
			self.dateCancel = try container.decodeTimestampIfPresent(forKey: .dateCancel)
			self.userBeneficiaryId = try container.decode(MultiType.self, forKey: .userBeneficiaryId).stringValue
			self.userValidatorId = try container.decodeIdIfPresent(forKey: .userValidatorId)
			self.userApprovedById = try container.decodeIdIfPresent(forKey: .userApprovedById)
			self.userCanceledById = try container.decodeIdIfPresent(forKey: .userCanceledById)
			self.userRefusedById = try container.decodeIdIfPresent(forKey: .userRefusedById)
			self.detailCanceled = try container.decodeIfPresent(MultiType.self, forKey: .detailCanceled)?.stringValue
			self.detailRefused = try container.decodeIfPresent(MultiType.self, forKey: .detailRefused)?.stringValue
			self.paid = try container.decode(MultiType.self, forKey: .paid).stringValue
			self.totalExclTax = try container.decode(MultiType.self, forKey: .totalExclTax).stringValue
			self.totalTax = try container.decode(MultiType.self, forKey: .totalTax).stringValue
			self.totalInclTax = try container.decode(MultiType.self, forKey: .totalInclTax).stringValue
			self.lines = try container.decodeIfPresent([DolibarrExpenseReportLine].self, forKey: .lines) ?? []
			try super.init(from: decoder)
			// `fk_user_author` is the beneficiary here, not the user who created the expense report
			let auditContainer = try decoder.container(keyedBy: AuditCodingKeys.self)
			self.creationUserId = Self.firstUserId(in: auditContainer, forKeys: [.userCreationId, .userCreationIdLegacy])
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

	public init(copying source: DolibarrExpenseReport) {
		self.ref = source.ref
		self.dateStart = source.dateStart
		self.dateEnd = source.dateEnd
		self.dateApprove = source.dateApprove
		self.dateRefuse = source.dateRefuse
		self.dateCancel = source.dateCancel
		self.userBeneficiaryId = source.userBeneficiaryId
		self.userValidatorId = source.userValidatorId
		self.userApprovedById = source.userApprovedById
		self.userCanceledById = source.userCanceledById
		self.userRefusedById = source.userRefusedById
		self.detailCanceled = source.detailCanceled
		self.detailRefused = source.detailRefused
		self.paid = source.paid
		self.totalExclTax = source.totalExclTax
		self.totalTax = source.totalTax
		self.totalInclTax = source.totalInclTax
		self.lines = source.lines.map { DolibarrExpenseReportLine(copying: $0) }
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrExpenseReport) {
		self.ref = source.ref
		self.dateStart = source.dateStart
		self.dateEnd = source.dateEnd
		self.dateApprove = source.dateApprove
		self.dateRefuse = source.dateRefuse
		self.dateCancel = source.dateCancel
		self.userBeneficiaryId = source.userBeneficiaryId
		self.userValidatorId = source.userValidatorId
		self.userApprovedById = source.userApprovedById
		self.userCanceledById = source.userCanceledById
		self.userRefusedById = source.userRefusedById
		self.detailCanceled = source.detailCanceled
		self.detailRefused = source.detailRefused
		self.paid = source.paid
		self.totalExclTax = source.totalExclTax
		self.totalTax = source.totalTax
		self.totalInclTax = source.totalInclTax
		self.lines = source.lines.map { DolibarrExpenseReportLine(copying: $0) }
		super.copy(source)
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(ref)
		hasher.combine(dateStart)
		hasher.combine(dateEnd)
		hasher.combine(optional: dateApprove)
		hasher.combine(optional: dateRefuse)
		hasher.combine(optional: dateCancel)
		hasher.combine(userBeneficiaryId)
		hasher.combine(optional: userValidatorId)
		hasher.combine(optional: userApprovedById)
		hasher.combine(optional: userCanceledById)
		hasher.combine(optional: userRefusedById)
		hasher.combine(optional: detailRefused)
		hasher.combine(optional: detailCanceled)
		hasher.combine(paid)
		hasher.combine(totalExclTax)
		hasher.combine(totalTax)
		hasher.combine(totalInclTax)
		hasher.combine(lines)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrExpenseReport else { return false }
		return ref == other.ref
		&& dateStart == other.dateStart
		&& dateEnd == other.dateEnd
		&& dateApprove == other.dateApprove
		&& dateRefuse == other.dateRefuse
		&& dateCancel == other.dateCancel
		&& userBeneficiaryId == other.userBeneficiaryId
		&& userValidatorId == other.userValidatorId
		&& userApprovedById == other.userApprovedById
		&& userCanceledById == other.userCanceledById
		&& userRefusedById == other.userRefusedById
		&& detailRefused == other.detailRefused
		&& detailCanceled == other.detailCanceled
		&& paid == other.paid
		&& totalExclTax == other.totalExclTax
		&& totalTax == other.totalTax
		&& totalInclTax == other.totalInclTax
		&& lines == other.lines
		&& super.isEqual(to: other)
	}

	/// Encodes the create and update body
	///
	/// Leaves out ``lines``: Dolibarr computes the totals from them, and they are written with the expense report's own line routes.
	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotEmpty(ref, forKey: .ref)
		try container.encodeIfNotZero(dateStart, forKey: .dateStart)
		try container.encodeIfNotZero(dateEnd, forKey: .dateEnd)
		try container.encodeIfPresentAndNotZero(dateApprove, forKey: .dateApprove)
		try container.encodeIfPresentAndNotZero(dateRefuse, forKey: .dateRefuse)
		try container.encodeIfPresentAndNotZero(dateCancel, forKey: .dateCancel)
		try container.encodeIfNotEmpty(userBeneficiaryId, forKey: .userBeneficiaryId)
		try container.encodeIfPresentAndNotEmpty(userValidatorId, forKey: .userValidatorId)
		try container.encodeIfPresentAndNotEmpty(userApprovedById, forKey: .userApprovedById)
		try container.encodeIfPresentAndNotEmpty(userCanceledById, forKey: .userCanceledById)
		try container.encodeIfPresentAndNotEmpty(userRefusedById, forKey: .userRefusedById)
		try container.encodeIfPresentAndNotEmpty(detailCanceled, forKey: .detailCanceled)
		try container.encodeIfPresentAndNotEmpty(detailRefused, forKey: .detailRefused)
		try container.encodeIfNotEmpty(paid, forKey: .paid)
		try container.encodeIfNotEmpty(totalExclTax, forKey: .totalExclTax)
		try container.encodeIfNotEmpty(totalTax, forKey: .totalTax)
		try container.encodeIfNotEmpty(totalInclTax, forKey: .totalInclTax)
		try super.encode(to: encoder)
	}

}
