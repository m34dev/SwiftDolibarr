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
//  DolibarrUserGroup.swift
//  SwiftDolibarr
//
//  Created by William Mead on 07/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr user group.
///
/// Decoded from `GET /users/groups`, `GET /users/groups/{group}` or `GET /users/{id}/groups`.
/// A user is added to a group with `GET /users/{id}/setGroup/{group}`, and removed with
/// `POST /users/{id}/remove-group/{group}` (Dolibarr v23+, admin only).
///
/// Read-only: encoding writes the decoded keys back, but creating or updating a group isn't supported.
///
/// ``members`` is only filled by `GET /users/groups/{group}?load_members=1` on Dolibarr v18 to v22:
/// the lists of groups never load the members, and Dolibarr v23+ strips them from the response.
///
/// - Note: Requires the **User** module included in Dolibarr core. Listing groups needs the users read right,
///   or the advanced `group_advance` `read` right when advanced permissions are enabled.
/// - SeeAlso: ``DolibarrUser``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrUserGroup: Hashable, Codable, DolibarrObject {

	// MARK: - Properties

	/// Group ID
	///
	/// - Mapped Dolibarr property: **id**
	public var id: String

	/// Group name
	///
	/// - Mapped Dolibarr property: **name**, or **nom** (legacy)
	public var name: String

	/// Group description
	///
	/// - Mapped Dolibarr property: **note**
	public var note: String?

	/// Entity (company) ID of the group, `0` for a group shared by all entities
	///
	/// - Mapped Dolibarr property: **entity**
	public var entityId: String?

	/// Users in the group, sorted by ID, empty when Dolibarr didn't load them
	///
	/// Dolibarr only sets the user's ID, login, names, photo, email, third party, entity, employee flag and status.
	///
	/// - Mapped Dolibarr property: **members**, an object keyed by user ID, or an empty array
	public var members: [DolibarrUser]

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case id
		case name
		case nameLegacy = "nom"
		case note
		case entityId = "entity"
		case members
	}

	// MARK: - Inits

	public init(
		id: String = "",
		name: String = "",
		note: String? = nil,
		entityId: String? = nil,
		members: [DolibarrUser] = []
	) {
		self.id = id
		self.name = name
		self.note = note
		self.entityId = entityId
		self.members = members
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.id = try container.decode(MultiType.self, forKey: .id).stringValue
			let name = try? container.decodeIfPresent(String.self, forKey: .name)
			let legacyName = try? container.decodeIfPresent(String.self, forKey: .nameLegacy)
			self.name = [name, legacyName].compactMap { $0 }.first { !$0.isEmpty } ?? ""
			self.note = (try? container.decodeIfPresent(String.self, forKey: .note)).flatMap { $0.isEmpty ? nil : $0 }
			self.entityId = try container.decodeIfPresent(MultiType.self, forKey: .entityId)?.stringValue
			self.members = try Self.decodeMembers(from: container)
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

	public init(copying source: DolibarrUserGroup) {
		self.id = source.id
		self.name = source.name
		self.note = source.note
		self.entityId = source.entityId
		self.members = source.members.map { DolibarrUser(copying: $0) }
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrUserGroup) {
		self.id = source.id
		self.name = source.name
		self.note = source.note
		self.entityId = source.entityId
		self.members = source.members.map { DolibarrUser(copying: $0) }
	}

	/// Decodes the members, which Dolibarr returns as an object keyed by user ID, or as an empty array when there are none or they aren't loaded
	private static func decodeMembers(from container: KeyedDecodingContainer<CodingKeys>) throws -> [DolibarrUser] {
		guard container.contains(.members), try !container.decodeNil(forKey: .members) else {
			return []
		}
		if let members = try? container.decode([String: DolibarrUser].self, forKey: .members) {
			return members.values.sorted { lhs, rhs in
				if let lhsId = Int(lhs.id), let rhsId = Int(rhs.id) {
					return lhsId < rhsId
				}
				return lhs.id < rhs.id
			}
		}
		return try container.decode([DolibarrUser].self, forKey: .members)
	}

	// MARK: - Protocol methods

	public func hash(into hasher: inout Hasher) {
		hasher.combine(id)
		hasher.combine(name)
		hasher.combine(note)
		hasher.combine(entityId)
		hasher.combine(members)
	}

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(id, forKey: .id)
		try container.encode(name, forKey: .name)
		try container.encodeIfPresent(note, forKey: .note)
		try container.encodeIfPresent(entityId, forKey: .entityId)
		if !members.isEmpty {
			try container.encode(members, forKey: .members)
		}
	}

	public static func == (lhs: DolibarrUserGroup, rhs: DolibarrUserGroup) -> Bool {
		lhs.id == rhs.id
		&& lhs.name == rhs.name
		&& lhs.note == rhs.note
		&& lhs.entityId == rhs.entityId
		&& lhs.members == rhs.members
	}

}
