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
//  DolibarrUserPermissionsUser.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/03/2026.
//

import Foundation

/// User management permissions for a Dolibarr user.
///
/// Each node maps a Dolibarr permission code, such as `lire`, `creer`, `supprimer` or `password`, to `1` when granted.
/// A node Dolibarr doesn't return decodes as empty. The computed properties read the rights the `/users` routes check.
/// Administrators pass these checks whatever their rights: check ``DolibarrUser/isAdmin`` too.
///
/// - SeeAlso: ``DolibarrUserPermissions``
public struct DolibarrUserPermissionsUser: Codable, Hashable {

	// MARK: - Properties

	/// Rights on other users: `lire`, `creer`, `password`, `supprimer`, `export`
	///
	/// - Mapped Dolibarr property: **user**
	public var user: [String: Int]

	/// Rights on one's own user: `creer`, `password`
	///
	/// - Mapped Dolibarr property: **self**
	public var userSelf: [String: Int]

	/// Advanced rights on other users, e.g. `readperms`, with advanced permissions enabled
	///
	/// - Mapped Dolibarr property: **user_advance**
	public var userAdvance: [String: Int]

	/// Advanced rights on one's own user, e.g. `readperms`, with advanced permissions enabled
	///
	/// - Mapped Dolibarr property: **self_advance**
	public var selfAdvance: [String: Int]

	/// Advanced rights on groups: `read`, `readperms`, `write`, `delete`, with advanced permissions enabled
	///
	/// - Mapped Dolibarr property: **group_advance**
	public var groupAdvance: [String: Int]

	// Computed

	/// Read other users, needed by `GET /users` and `GET /users/{id}` for another user (**user** `lire`)
	public var canReadUsers: Bool {
		user["lire"] == 1
	}

	/// Create and update other users, and add them to groups (**user** `creer`)
	public var canCreateUsers: Bool {
		user["creer"] == 1
	}

	/// Delete users (**user** `supprimer`)
	public var canDeleteUsers: Bool {
		user["supprimer"] == 1
	}

	/// Change other users' passwords (**user** `password`). Setting a password through the API also needs admin.
	public var canChangeUsersPassword: Bool {
		user["password"] == 1
	}

	/// Update one's own user (**self** `creer`)
	public var canUpdateSelf: Bool {
		userSelf["creer"] == 1
	}

	/// Change one's own password (**self** `password`)
	public var canChangeOwnPassword: Bool {
		userSelf["password"] == 1
	}

	/// Read groups when advanced permissions are enabled (**group_advance** `read`)
	public var canReadGroups: Bool {
		groupAdvance["read"] == 1
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case user
		case userSelf = "self"
		case userAdvance = "user_advance"
		case selfAdvance = "self_advance"
		case groupAdvance = "group_advance"
	}

	// MARK: - Inits

	public init(
		user: [String: Int] = [:],
		userSelf: [String: Int] = [:],
		userAdvance: [String: Int] = [:],
		selfAdvance: [String: Int] = [:],
		groupAdvance: [String: Int] = [:]
	) {
		self.user = user
		self.userSelf = userSelf
		self.userAdvance = userAdvance
		self.selfAdvance = selfAdvance
		self.groupAdvance = groupAdvance
	}

	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		// Dolibarr only returns the nodes holding a granted right
		self.user = try container.decodeIfPresent([String: Int].self, forKey: .user) ?? [:]
		self.userSelf = try container.decodeIfPresent([String: Int].self, forKey: .userSelf) ?? [:]
		self.userAdvance = try container.decodeIfPresent([String: Int].self, forKey: .userAdvance) ?? [:]
		self.selfAdvance = try container.decodeIfPresent([String: Int].self, forKey: .selfAdvance) ?? [:]
		self.groupAdvance = try container.decodeIfPresent([String: Int].self, forKey: .groupAdvance) ?? [:]
	}

}
