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
//  DolibarrUserPermissionsMO.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//

import Foundation

/// MRP (manufacturing orders) module permissions for a Dolibarr user.
///
/// Each permission is `1` when granted. A node Dolibarr doesn't return decodes as empty.
/// The computed properties read the rights the `/mos` routes check.
/// Administrators pass these checks whatever their rights: check ``DolibarrUser/isAdmin`` too.
///
/// - Mapped Dolibarr property: **mrp**
/// - SeeAlso: ``DolibarrUserPermissions``
/// - SeeAlso: ``DolibarrMO``
public struct DolibarrUserPermissionsMO: Codable, Hashable {

	// MARK: - Properties

	public var read: Int?
	public var write: Int?
	public var delete: Int?

	// Computed

	/// Read manufacturing orders (**read**)
	public var canReadMOs: Bool {
		read == 1
	}

	/// Create, update, validate, produce and consume manufacturing orders (**write**)
	public var canCreateMOs: Bool {
		write == 1
	}

	/// Delete manufacturing orders (**delete**)
	public var canDeleteMOs: Bool {
		delete == 1
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case read
		case write
		case delete
	}

	// MARK: - Inits

	public init(
		read: Int? = nil,
		write: Int? = nil,
		delete: Int? = nil
	) {
		self.read = read
		self.write = write
		self.delete = delete
	}

	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.read = try container.decodeIfPresent(MultiType.self, forKey: .read)?.intValue
		self.write = try container.decodeIfPresent(MultiType.self, forKey: .write)?.intValue
		self.delete = try container.decodeIfPresent(MultiType.self, forKey: .delete)?.intValue
	}

}
