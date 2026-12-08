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
//  DolibarrLeaveType.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr leave type, such as paid leave or sick leave.
///
/// Maps to the Dolibarr `/setup/dictionary/holiday_types` REST API endpoint (table `c_holiday_types`).
/// The ``id`` is the value of ``DolibarrLeave/typeId``. Pass `fk_country` to the endpoint
/// to get the types of a country and the types of every country, and `lang` to get a translated ``label``.
///
/// - Note: Requires the **Holiday (Leave request)** module to be activated in Dolibarr, and the `read` leave right.
/// - SeeAlso: ``DolibarrLeave``
public struct DolibarrLeaveType: Hashable, Decodable, Sendable, DolibarrObject {

	// MARK: - Properties

	/// Leave type ID
	///
	/// - Mapped Dolibarr property: **rowid**
	public var id: String

	/// Leave type code, e.g. `LEAVE_PAID`
	public var code: String

	/// Display label
	public var label: String

	/// Whether leave of this type is deducted from the user's leave balance: `"1"` or `"0"`
	public var affect: String

	/// Minimum notice, in days, to request leave of this type
	public var delay: Int?

	/// Days of leave of this type earned each month, added to the balance by Dolibarr
	///
	/// - Mapped Dolibarr property: **newbymonth**
	public var newByMonth: Double?

	/// ID of the country of this leave type, `nil` for every country
	///
	/// - Mapped Dolibarr property: **fk_country**
	public var countryId: String?

	// Computed

	/// Whether leave of this type is deducted from the user's leave balance
	public var affectsBalance: Bool {
		affect == "1"
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case id = "rowid"
		case code
		case label
		case affect
		case delay
		case newByMonth = "newbymonth"
		case countryId = "fk_country"
	}

	// MARK: - Inits

	public init(
		id: String = "",
		code: String = "",
		label: String = "",
		affect: String = "",
		delay: Int? = nil,
		newByMonth: Double? = nil,
		countryId: String? = nil
	) {
		self.id = id
		self.code = code
		self.label = label
		self.affect = affect
		self.delay = delay
		self.newByMonth = newByMonth
		self.countryId = countryId
	}

	public init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.id = try container.decode(MultiType.self, forKey: .id).stringValue
			self.code = try container.decode(MultiType.self, forKey: .code).stringValue
			self.label = try container.decodeIfPresent(String.self, forKey: .label) ?? ""
			self.affect = try container.decodeIfPresent(MultiType.self, forKey: .affect)?.stringValue ?? ""
			self.delay = try container.decodeIfPresent(MultiType.self, forKey: .delay)?.intValue
			self.newByMonth = try container.decodeIfPresent(MultiType.self, forKey: .newByMonth)?.doubleValue
			self.countryId = try container.decodeIdIfPresent(forKey: .countryId)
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

}
