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
//  DolibarrLeaveRefusal.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation

/// The body of a leave request refusal.
///
/// Encoded as the body of `POST /holidays/{id}/refuse`, which requires a reason.
/// Refusing needs the `approve` leave right, and only the approver of a leave request awaiting approval,
/// or a user who also has the `writeall` right, can refuse it.
/// The reason is then returned in ``DolibarrLeave/detailRefused``.
///
/// - SeeAlso: ``DolibarrLeave``
public struct DolibarrLeaveRefusal: Encodable, Hashable, Sendable {

	// MARK: - Properties

	/// Reason for the refusal
	///
	/// - Mapped Dolibarr property: **detail_refuse**
	public var reason: String

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case reason = "detail_refuse"
	}

	// MARK: - Inits

	public init(reason: String) {
		self.reason = reason
	}

}
