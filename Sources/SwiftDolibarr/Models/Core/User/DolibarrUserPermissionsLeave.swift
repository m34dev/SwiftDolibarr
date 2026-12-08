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
//  DolibarrUserPermissionsLeave.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation

/// Leave request module permissions for a Dolibarr user.
///
/// Each permission is `1` when granted. The computed properties read the rights the `/holidays` routes check.
/// "Own" leave requests are those of the user and of the users of their hierarchy.
/// Administrators pass these checks whatever their rights: check ``DolibarrUser/isAdmin`` too.
///
/// - Mapped Dolibarr property: **holiday**
/// - SeeAlso: ``DolibarrUserPermissions``
/// - SeeAlso: ``DolibarrLeave``
public struct DolibarrUserPermissionsLeave: Codable, Hashable {

	// MARK: - Properties

	public var read: Int?
	public var write: Int?
	public var delete: Int?
	public var approve: Int?
	public var readall: Int?
	public var writeall: Int?
	public var defineHoliday: Int?

	// Computed

	/// Read own leave requests (**read**)
	public var canReadOwnLeave: Bool {
		read == 1
	}

	/// Read everybody's leave requests (**readall**)
	public var canReadAllLeave: Bool {
		readall == 1
	}

	/// Create, modify, validate and cancel own leave requests (**write**)
	public var canRequestLeave: Bool {
		write == 1
	}

	/// Create, modify and validate everybody's leave requests (**writeall**).
	/// Along with ``canApproveLeave``, approve or refuse leave requests whoever their approver is.
	public var canRequestLeaveForAll: Bool {
		writeall == 1
	}

	/// Delete leave requests (**delete**)
	public var canDeleteLeave: Bool {
		delete == 1
	}

	/// Approve or refuse the leave requests the user is the approver of, and be chosen as an approver (**approve**).
	/// Approvers can also cancel leave requests.
	public var canApproveLeave: Bool {
		approve == 1
	}

	/// Set up users' leave and update their leave balances (**define_holiday**)
	public var canSetUpLeave: Bool {
		defineHoliday == 1
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case read
		case write
		case delete
		case approve
		case readall
		case writeall
		case defineHoliday = "define_holiday"
	}

	// MARK: - Inits

	public init(
		read: Int? = nil,
		write: Int? = nil,
		delete: Int? = nil,
		approve: Int? = nil,
		readall: Int? = nil,
		writeall: Int? = nil,
		defineHoliday: Int? = nil
	) {
		self.read = read
		self.write = write
		self.delete = delete
		self.approve = approve
		self.readall = readall
		self.writeall = writeall
		self.defineHoliday = defineHoliday
	}

	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.read = try container.decodeIfPresent(MultiType.self, forKey: .read)?.intValue
		self.write = try container.decodeIfPresent(MultiType.self, forKey: .write)?.intValue
		self.delete = try container.decodeIfPresent(MultiType.self, forKey: .delete)?.intValue
		self.approve = try container.decodeIfPresent(MultiType.self, forKey: .approve)?.intValue
		self.readall = try container.decodeIfPresent(MultiType.self, forKey: .readall)?.intValue
		self.writeall = try container.decodeIfPresent(MultiType.self, forKey: .writeall)?.intValue
		self.defineHoliday = try container.decodeIfPresent(MultiType.self, forKey: .defineHoliday)?.intValue
	}

}
