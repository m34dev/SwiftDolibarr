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
//  DolibarrUser.swift
//  SwiftDolibarr
//
//  Created by William Mead on 26/12/2024.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr user object.
///
/// Maps to the Dolibarr `/users` REST API endpoint. Includes identity, contact, employment and hierarchy
/// information, and module-level permissions via ``rights``.
///
/// Encoding follows the rules of `POST /users` and `PUT /users/{id}`:
/// - ``admin`` is only sent when it is `"1"`: Dolibarr refuses any change of the admin flag from a non-admin,
///   and never lets the API reset it, so sending `"0"` fails even when creating a user.
/// - ``password`` is only sent when not empty. Dolibarr never returns it, and only lets an admin set it.
/// - Salary and HR personal information (`salary`, `thm`, `tjm`, `national_registration_number`) are not mapped:
///   Dolibarr strips them for users without the rights to read them, and refuses them on update.
/// - The status is sent as both `status` and `statut`: users have no status route, and Dolibarr v18 reads only `statut`.
/// - Hierarchy IDs (``supervisorId``, ``expenseValidatorId``, ``holidayValidatorId``) decode `0` or an empty value as `nil`,
///   which is not sent. Set an empty string to clear one.
///
/// - Note: Requires the **User** module included in Dolibarr core.
/// - SeeAlso: ``DolibarrUserPermissions``
/// - SeeAlso: ``DolibarrUserGroup``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrUser: CommonBusinessObject, DolibarrPeopleObject, Locatable {

	// MARK: - Properties

	// Account

	/// Administrator flag, `"1"` for an administrator
	///
	/// Only sent when `"1"`: the API can't reset it.
	public var admin: String

	/// User login
	public var login: String

	/// New password, only sent on create or update when not empty
	///
	/// Dolibarr never returns it, and only an admin with the users password permission can set it.
	///
	/// - Mapped Dolibarr property: **pass**
	public var password: String?

	/// User language code, e.g. `fr_FR`
	public var lang: String?

	/// Last login date (Unix timestamp, read-only)
	///
	/// - Mapped Dolibarr property: **datelastlogin**
	public var dateLastLogin: Int?

	/// Previous login date (Unix timestamp, read-only)
	///
	/// - Mapped Dolibarr property: **datepreviouslogin**
	public var datePreviousLogin: Int?

	// Identity

	/// User last name
	///
	/// Decoded as an empty string when Dolibarr returns `null`, e.g. for a user created with a login only.
	public var lastname: String

	/// User first name
	public var firstname: String?

	/// User civility code
	///
	/// - Mapped Dolibarr property: **civility_code**
	public var civilityCode: String?

	/// User gender: `man`, `woman` or `other`
	public var gender: String?

	/// User birth date (Unix timestamp)
	public var birth: Int?

	/// User photo file name (read-only: set by uploading the photo in Dolibarr)
	///
	/// The file is in the user's `photos` directory: download it with the `user` module part
	/// and the original file `<id>/photos/<photo>`, or its thumbnail `<id>/photos/thumbs/<name>_small.<ext>`.
	/// `nil` when the user has no photo.
	public var photo: String?

	// Contact

	/// User professional email address
	public var email: String?

	/// User personal email address
	///
	/// - Mapped Dolibarr property: **personal_email**
	public var personalEmail: String?

	/// User office phone number
	///
	/// - Mapped Dolibarr property: **office_phone**
	public var officePhone: String?

	/// User office fax number
	///
	/// - Mapped Dolibarr property: **office_fax**
	public var officeFax: String?

	/// User professional mobile phone number
	///
	/// - Mapped Dolibarr property: **user_mobile**
	public var userMobile: String?

	/// User personal mobile phone number
	///
	/// - Mapped Dolibarr property: **personal_mobile**
	public var personalMobile: String?

	/// User social networks
	public var socialnetworks: [String: String]?

	/// User email signature (HTML)
	public var signature: String?

	// Address

	/// User address lines
	public var address: String?

	/// User zip code (address)
	///
	/// - Mapped Dolibarr property: **zip**
	public var zipCode: String?

	/// User city (address)
	///
	/// - Mapped Dolibarr property: **town**
	public var city: String?

	/// User country ID (address)
	///
	/// - Mapped Dolibarr property: **country_id**
	public var countryId: String?

	/// User country code (address)
	///
	/// - Mapped Dolibarr property: **country_code**
	public var countryCode: String?

	// Employment

	/// Employee flag, `"1"` for an employee
	public var employee: String?

	/// User job position
	public var job: String?

	/// Employee reference
	///
	/// - Mapped Dolibarr property: **ref_employee**
	public var refEmployee: String?

	/// Employment start date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **dateemployment**
	public var dateEmployment: Int?

	/// Employment end date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **dateemploymentend**
	public var dateEmploymentEnd: Int?

	// Hierarchy

	/// Supervisor user ID, an empty string to clear it
	///
	/// - Mapped Dolibarr property: **fk_user**
	public var supervisorId: String?

	/// Expense report validator user ID, an empty string to clear it
	///
	/// - Mapped Dolibarr property: **fk_user_expense_validator**
	public var expenseValidatorId: String?

	/// Leave request validator user ID, an empty string to clear it
	///
	/// The default ``DolibarrLeave/approverId`` of the user's leave requests, or else the ``supervisorId``.
	///
	/// - Mapped Dolibarr property: **fk_user_holiday_validator**
	public var holidayValidatorId: String?

	// External user (read-only)

	/// Third party ID of an external user, `nil` for an internal user
	///
	/// - Mapped Dolibarr property: **socid**
	public var thirdPartyId: String?

	/// Contact ID of an external user
	///
	/// - Mapped Dolibarr property: **contact_id**
	public var contactId: String?

	// Permissions

	/// User permissions, returned with `includepermissions=1`
	public var rights: DolibarrUserPermissions?

	// Audit

	// Computed

	/// Associated user status type: ``DolibarrObjectStatus/userDisabled`` or ``DolibarrObjectStatus/userEnabled``
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.users.first(where: { $0.code == statusCode }) else {
			return .unknown
		}
		return status
	}

	/// User full name (firstname + lastname), or the login when both are empty
	public var name: String {
		let fullName = [firstname, lastname]
			.compactMap { $0 }
			.filter { !$0.isEmpty }
			.joined(separator: " ")
		return fullName.isEmpty ? login : fullName
	}

	/// Whether the user is an administrator
	public var isAdmin: Bool {
		admin == "1"
	}

	/// Whether the user is an employee
	public var isEmployee: Bool {
		employee == "1"
	}

	/// Whether the user is an external user, linked to a third party
	public var isExternal: Bool {
		thirdPartyId != nil
	}

	/// Last login date
	public var dateLastLoggedIn: Date? {
		Self.date(from: dateLastLogin)
	}

	/// Previous login date
	public var datePreviousLoggedIn: Date? {
		Self.date(from: datePreviousLogin)
	}

	// Deprecated

	@available(*, deprecated, renamed: "thirdPartyId")
	public var socid: String? {
		get { thirdPartyId }
		set { thirdPartyId = newValue }
	}

	@available(*, deprecated, renamed: "modificationTimestamp")
	public var dateModification: Int? {
		get { modificationTimestamp }
		set { modificationTimestamp = newValue }
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case admin
		case login
		case password = "pass"
		case lang
		case dateLastLogin = "datelastlogin"
		case datePreviousLogin = "datepreviouslogin"
		case lastname
		case firstname
		case civilityCode = "civility_code"
		case gender
		case birth
		case photo
		case email
		case personalEmail = "personal_email"
		case officePhone = "office_phone"
		case officeFax = "office_fax"
		case userMobile = "user_mobile"
		case personalMobile = "personal_mobile"
		case socialnetworks
		case signature
		case address
		case zipCode = "zip"
		case city = "town"
		case countryId = "country_id"
		case countryCode = "country_code"
		case employee
		case job
		case refEmployee = "ref_employee"
		case dateEmployment = "dateemployment"
		case dateEmploymentEnd = "dateemploymentend"
		case supervisorId = "fk_user"
		case expenseValidatorId = "fk_user_expense_validator"
		case holidayValidatorId = "fk_user_holiday_validator"
		case thirdPartyId = "socid"
		case contactId = "contact_id"
		case rights
	}

	// MARK: - Inits

	public init(
		admin: String = "",
		login: String = "",
		password: String? = nil,
		lang: String? = nil,
		dateLastLogin: Int? = nil,
		datePreviousLogin: Int? = nil,
		lastname: String = "",
		firstname: String? = nil,
		civilityCode: String? = nil,
		gender: String? = nil,
		birth: Int? = nil,
		photo: String? = nil,
		email: String? = nil,
		personalEmail: String? = nil,
		officePhone: String? = nil,
		officeFax: String? = nil,
		userMobile: String? = nil,
		personalMobile: String? = nil,
		socialnetworks: [String: String]? = nil,
		signature: String? = nil,
		address: String? = nil,
		zipCode: String? = nil,
		city: String? = nil,
		countryId: String? = nil,
		countryCode: String? = nil,
		employee: String? = nil,
		job: String? = nil,
		refEmployee: String? = nil,
		dateEmployment: Int? = nil,
		dateEmploymentEnd: Int? = nil,
		supervisorId: String? = nil,
		expenseValidatorId: String? = nil,
		holidayValidatorId: String? = nil,
		thirdPartyId: String? = nil,
		contactId: String? = nil,
		rights: DolibarrUserPermissions? = nil,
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
		self.admin = admin
		self.login = login
		self.password = password
		self.lang = lang
		self.dateLastLogin = dateLastLogin
		self.datePreviousLogin = datePreviousLogin
		self.lastname = lastname
		self.firstname = firstname
		self.civilityCode = civilityCode
		self.gender = gender
		self.birth = birth
		self.photo = photo
		self.email = email
		self.personalEmail = personalEmail
		self.officePhone = officePhone
		self.officeFax = officeFax
		self.userMobile = userMobile
		self.personalMobile = personalMobile
		self.socialnetworks = socialnetworks
		self.signature = signature
		self.address = address
		self.zipCode = zipCode
		self.city = city
		self.countryId = countryId
		self.countryCode = countryCode
		self.employee = employee
		self.job = job
		self.refEmployee = refEmployee
		self.dateEmployment = dateEmployment
		self.dateEmploymentEnd = dateEmploymentEnd
		self.supervisorId = supervisorId
		self.expenseValidatorId = expenseValidatorId
		self.holidayValidatorId = holidayValidatorId
		self.thirdPartyId = thirdPartyId
		self.contactId = contactId
		self.rights = rights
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
			// Account
			self.admin = try container.decodeIfPresent(MultiType.self, forKey: .admin)?.stringValue ?? "0"
			self.login = try container.decodeIfPresent(MultiType.self, forKey: .login)?.stringValue ?? ""
			self.password = nil
			self.lang = Self.nonEmpty(try? container.decodeIfPresent(String.self, forKey: .lang))
			self.dateLastLogin = try container.decodeTimestampIfPresent(forKey: .dateLastLogin)
			self.datePreviousLogin = try container.decodeTimestampIfPresent(forKey: .datePreviousLogin)
			// Identity
			self.lastname = (try? container.decodeIfPresent(String.self, forKey: .lastname)) ?? ""
			self.firstname = try? container.decodeIfPresent(String.self, forKey: .firstname)
			self.civilityCode = Self.nonEmpty(try? container.decodeIfPresent(String.self, forKey: .civilityCode))
			self.gender = Self.nonEmpty(try? container.decodeIfPresent(String.self, forKey: .gender))
			self.birth = try container.decodeTimestampIfPresent(forKey: .birth)
			self.photo = Self.nonEmpty(try? container.decodeIfPresent(String.self, forKey: .photo))
			// Contact
			self.email = try? container.decodeIfPresent(String.self, forKey: .email)
			self.personalEmail = try? container.decodeIfPresent(String.self, forKey: .personalEmail)
			self.officePhone = try container.decodeIfPresent(MultiType.self, forKey: .officePhone)?.stringValue
			self.officeFax = try container.decodeIfPresent(MultiType.self, forKey: .officeFax)?.stringValue
			self.userMobile = try container.decodeIfPresent(MultiType.self, forKey: .userMobile)?.stringValue
			self.personalMobile = try container.decodeIfPresent(MultiType.self, forKey: .personalMobile)?.stringValue
			// Dolibarr returns an empty array when there is no social network
			self.socialnetworks = try? container.decodeIfPresent([String: String].self, forKey: .socialnetworks)
			self.signature = try? container.decodeIfPresent(String.self, forKey: .signature)
			// Address
			self.address = try? container.decodeIfPresent(String.self, forKey: .address)
			self.zipCode = try container.decodeIfPresent(MultiType.self, forKey: .zipCode)?.stringValue
			self.city = try? container.decodeIfPresent(String.self, forKey: .city)
			self.countryId = try container.decodeIdIfPresent(forKey: .countryId)
			self.countryCode = Self.nonEmpty(try? container.decodeIfPresent(String.self, forKey: .countryCode))
			// Employment
			self.employee = try container.decodeIfPresent(MultiType.self, forKey: .employee)?.stringValue
			self.job = try? container.decodeIfPresent(String.self, forKey: .job)
			self.refEmployee = try container.decodeIfPresent(MultiType.self, forKey: .refEmployee)?.stringValue
			self.dateEmployment = try container.decodeTimestampIfPresent(forKey: .dateEmployment)
			self.dateEmploymentEnd = try container.decodeTimestampIfPresent(forKey: .dateEmploymentEnd)
			// Hierarchy
			self.supervisorId = try container.decodeIdIfPresent(forKey: .supervisorId)
			self.expenseValidatorId = try container.decodeIdIfPresent(forKey: .expenseValidatorId)
			self.holidayValidatorId = try container.decodeIdIfPresent(forKey: .holidayValidatorId)
			// External user
			self.thirdPartyId = try container.decodeIdIfPresent(forKey: .thirdPartyId)
			self.contactId = try container.decodeIdIfPresent(forKey: .contactId)
			// Permissions
			self.rights = try container.decodeIfPresent(DolibarrUserPermissions.self, forKey: .rights)
			// Audit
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

	public init(copying source: DolibarrUser) {
		self.admin = source.admin
		self.login = source.login
		self.password = source.password
		self.lang = source.lang
		self.dateLastLogin = source.dateLastLogin
		self.datePreviousLogin = source.datePreviousLogin
		self.lastname = source.lastname
		self.firstname = source.firstname
		self.civilityCode = source.civilityCode
		self.gender = source.gender
		self.birth = source.birth
		self.photo = source.photo
		self.email = source.email
		self.personalEmail = source.personalEmail
		self.officePhone = source.officePhone
		self.officeFax = source.officeFax
		self.userMobile = source.userMobile
		self.personalMobile = source.personalMobile
		self.socialnetworks = source.socialnetworks
		self.signature = source.signature
		self.address = source.address
		self.zipCode = source.zipCode
		self.city = source.city
		self.countryId = source.countryId
		self.countryCode = source.countryCode
		self.employee = source.employee
		self.job = source.job
		self.refEmployee = source.refEmployee
		self.dateEmployment = source.dateEmployment
		self.dateEmploymentEnd = source.dateEmploymentEnd
		self.supervisorId = source.supervisorId
		self.expenseValidatorId = source.expenseValidatorId
		self.holidayValidatorId = source.holidayValidatorId
		self.thirdPartyId = source.thirdPartyId
		self.contactId = source.contactId
		self.rights = source.rights
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrUser) {
		self.admin = source.admin
		self.login = source.login
		self.password = source.password
		self.lang = source.lang
		self.dateLastLogin = source.dateLastLogin
		self.datePreviousLogin = source.datePreviousLogin
		self.lastname = source.lastname
		self.firstname = source.firstname
		self.civilityCode = source.civilityCode
		self.gender = source.gender
		self.birth = source.birth
		self.photo = source.photo
		self.email = source.email
		self.personalEmail = source.personalEmail
		self.officePhone = source.officePhone
		self.officeFax = source.officeFax
		self.userMobile = source.userMobile
		self.personalMobile = source.personalMobile
		self.socialnetworks = source.socialnetworks
		self.signature = source.signature
		self.address = source.address
		self.zipCode = source.zipCode
		self.city = source.city
		self.countryId = source.countryId
		self.countryCode = source.countryCode
		self.employee = source.employee
		self.job = source.job
		self.refEmployee = source.refEmployee
		self.dateEmployment = source.dateEmployment
		self.dateEmploymentEnd = source.dateEmploymentEnd
		self.supervisorId = source.supervisorId
		self.expenseValidatorId = source.expenseValidatorId
		self.holidayValidatorId = source.holidayValidatorId
		self.thirdPartyId = source.thirdPartyId
		self.contactId = source.contactId
		self.rights = source.rights
		super.copy(source)
	}

	// MARK: - Protocol methods

	/// Hashes the user's fields, except the write-only ``password`` and the read-only ``dateModification``
	override public func hash(into hasher: inout Hasher) {
		hasher.combine(admin)
		hasher.combine(login)
		hasher.combine(optional: lang)
		hasher.combine(optional: dateLastLogin)
		hasher.combine(optional: datePreviousLogin)
		hasher.combine(lastname)
		hasher.combine(optional: firstname)
		hasher.combine(optional: civilityCode)
		hasher.combine(optional: gender)
		hasher.combine(optional: birth)
		hasher.combine(optional: photo)
		hasher.combine(optional: email)
		hasher.combine(optional: personalEmail)
		hasher.combine(optional: officePhone)
		hasher.combine(optional: officeFax)
		hasher.combine(optional: userMobile)
		hasher.combine(optional: personalMobile)
		hasher.combine(optional: socialnetworks)
		hasher.combine(optional: signature)
		hasher.combine(optional: address)
		hasher.combine(optional: zipCode)
		hasher.combine(optional: city)
		hasher.combine(optional: countryId)
		hasher.combine(optional: countryCode)
		hasher.combine(optional: employee)
		hasher.combine(optional: job)
		hasher.combine(optional: refEmployee)
		hasher.combine(optional: dateEmployment)
		hasher.combine(optional: dateEmploymentEnd)
		hasher.combine(optional: supervisorId)
		hasher.combine(optional: expenseValidatorId)
		hasher.combine(optional: holidayValidatorId)
		hasher.combine(optional: thirdPartyId)
		hasher.combine(optional: contactId)
		hasher.combine(optional: rights)
		super.hash(into: &hasher)
	}

	/// Compares the user's fields, except the write-only ``password`` and the read-only ``dateModification``
	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrUser else { return false }
		return admin == other.admin
		&& login == other.login
		&& lang == other.lang
		&& dateLastLogin == other.dateLastLogin
		&& datePreviousLogin == other.datePreviousLogin
		&& lastname == other.lastname
		&& firstname == other.firstname
		&& civilityCode == other.civilityCode
		&& gender == other.gender
		&& birth == other.birth
		&& photo == other.photo
		&& email == other.email
		&& personalEmail == other.personalEmail
		&& officePhone == other.officePhone
		&& officeFax == other.officeFax
		&& userMobile == other.userMobile
		&& personalMobile == other.personalMobile
		&& socialnetworks == other.socialnetworks
		&& signature == other.signature
		&& address == other.address
		&& zipCode == other.zipCode
		&& city == other.city
		&& countryId == other.countryId
		&& countryCode == other.countryCode
		&& employee == other.employee
		&& job == other.job
		&& refEmployee == other.refEmployee
		&& dateEmployment == other.dateEmployment
		&& dateEmploymentEnd == other.dateEmploymentEnd
		&& supervisorId == other.supervisorId
		&& expenseValidatorId == other.expenseValidatorId
		&& holidayValidatorId == other.holidayValidatorId
		&& thirdPartyId == other.thirdPartyId
		&& contactId == other.contactId
		&& rights == other.rights
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		// Account
		if isAdmin {
			// An unchanged admin flag is accepted, while "0" is refused as a change or a reset
			try container.encode(admin, forKey: .admin)
		}
		try container.encodeIfNotEmpty(login, forKey: .login)
		try container.encodeIfPresentAndNotEmpty(password, forKey: .password)
		try container.encodeIfPresent(lang, forKey: .lang)
		// Identity
		try container.encodeIfNotEmpty(lastname, forKey: .lastname)
		try container.encodeIfPresent(firstname, forKey: .firstname)
		try container.encodeIfPresent(civilityCode, forKey: .civilityCode)
		try container.encodeIfPresent(gender, forKey: .gender)
		try container.encodeIfPresentAndNotZero(birth, forKey: .birth)
		// Contact
		try container.encodeIfPresent(email, forKey: .email)
		try container.encodeIfPresent(personalEmail, forKey: .personalEmail)
		try container.encodeIfPresent(officePhone, forKey: .officePhone)
		try container.encodeIfPresent(officeFax, forKey: .officeFax)
		try container.encodeIfPresent(userMobile, forKey: .userMobile)
		try container.encodeIfPresent(personalMobile, forKey: .personalMobile)
		try container.encodeIfPresent(socialnetworks, forKey: .socialnetworks)
		try container.encodeIfPresent(signature, forKey: .signature)
		// Address
		try container.encodeIfPresent(address, forKey: .address)
		try container.encodeIfPresent(zipCode, forKey: .zipCode)
		try container.encodeIfPresent(city, forKey: .city)
		try container.encodeIfPresent(countryId, forKey: .countryId)
		try container.encodeIfPresent(countryCode, forKey: .countryCode)
		// Employment
		try container.encodeIfPresent(employee, forKey: .employee)
		try container.encodeIfPresent(job, forKey: .job)
		try container.encodeIfPresent(refEmployee, forKey: .refEmployee)
		try container.encodeIfPresentAndNotZero(dateEmployment, forKey: .dateEmployment)
		try container.encodeIfPresentAndNotZero(dateEmploymentEnd, forKey: .dateEmploymentEnd)
		// Hierarchy: an empty string clears the user
		try container.encodeIfPresent(supervisorId, forKey: .supervisorId)
		try container.encodeIfPresent(expenseValidatorId, forKey: .expenseValidatorId)
		try container.encodeIfPresent(holidayValidatorId, forKey: .holidayValidatorId)
		// No status route: enabled or disabled is set through the body. Dolibarr v18 reads only `statut`
		try encodeStatusCode(to: encoder, includingLegacyKey: true)
		try super.encode(to: encoder)
	}

	// MARK: - Private methods

	private static func nonEmpty(_ value: String?) -> String? {
		guard let value, !value.isEmpty else { return nil }
		return value
	}

}
