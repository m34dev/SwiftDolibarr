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

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case id
		case name
		case nameLegacy = "nom"
		case note
		case entityId = "entity"
	}

	// MARK: - Inits

	public init(
		id: String = "",
		name: String = "",
		note: String? = nil,
		entityId: String? = nil
	) {
		self.id = id
		self.name = name
		self.note = note
		self.entityId = entityId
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
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrUserGroup) {
		self.id = source.id
		self.name = source.name
		self.note = source.note
		self.entityId = source.entityId
	}

	// MARK: - Protocol methods

	public func hash(into hasher: inout Hasher) {
		hasher.combine(id)
		hasher.combine(name)
		hasher.combine(note)
		hasher.combine(entityId)
	}

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(id, forKey: .id)
		try container.encode(name, forKey: .name)
		try container.encodeIfPresent(note, forKey: .note)
		try container.encodeIfPresent(entityId, forKey: .entityId)
	}

	public static func == (lhs: DolibarrUserGroup, rhs: DolibarrUserGroup) -> Bool {
		lhs.id == rhs.id
		&& lhs.name == rhs.name
		&& lhs.note == rhs.note
		&& lhs.entityId == rhs.entityId
	}

}
