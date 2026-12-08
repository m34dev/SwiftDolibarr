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
//  DolibarrPublicHoliday.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr public holiday, a day off that isn't counted in leave requests.
///
/// Maps to the Dolibarr `/setup/dictionary/public_holiday` REST API endpoint (table `c_hrm_public_holiday`).
/// A public holiday is either a fixed date, from ``day``, ``month`` and ``year``, or a ``dayRule`` that
/// Dolibarr computes each year, such as Easter Monday. Pass `fk_country` to the endpoint to get the public holidays
/// of a country and those of every country, and `lang` to get a translated ``label``.
///
/// - Note: Requires the **Holiday (Leave request)** module to be activated in Dolibarr, and the `read` leave right.
/// - SeeAlso: ``DolibarrLeave``
public struct DolibarrPublicHoliday: Hashable, Decodable, Sendable, DolibarrObject {

	// MARK: - Properties

	/// Public holiday ID
	public var id: String

	/// Public holiday code, e.g. `NEWYEARDAY1`
	public var code: String

	/// Display label, the translated code
	public var label: String

	/// Rule Dolibarr uses to compute a moving public holiday, e.g. `eastermonday`, `ascension`, `pentecost` or `whitemonday`.
	/// `nil` for a fixed date.
	///
	/// - Mapped Dolibarr property: **dayrule**
	public var dayRule: String?

	/// Day of the month of a fixed date
	public var day: Int?

	/// Month of a fixed date, from 1 to 12
	public var month: Int?

	/// Year of a public holiday that happens once, `nil` for one that happens every year
	public var year: Int?

	/// ID of the country of this public holiday, `nil` for every country
	///
	/// - Mapped Dolibarr property: **fk_country**
	public var countryId: String?

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case id
		case code
		case label
		case dayRule = "dayrule"
		case day
		case month
		case year
		case countryId = "fk_country"
	}

	// MARK: - Inits

	public init(
		id: String = "",
		code: String = "",
		label: String = "",
		dayRule: String? = nil,
		day: Int? = nil,
		month: Int? = nil,
		year: Int? = nil,
		countryId: String? = nil
	) {
		self.id = id
		self.code = code
		self.label = label
		self.dayRule = dayRule
		self.day = day
		self.month = month
		self.year = year
		self.countryId = countryId
	}

	public init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.id = try container.decode(MultiType.self, forKey: .id).stringValue
			let code = try container.decode(MultiType.self, forKey: .code).stringValue
			self.code = code
			self.label = try container.decodeIfPresent(String.self, forKey: .label) ?? code
			let dayRule = try container.decodeIfPresent(String.self, forKey: .dayRule)
			self.dayRule = dayRule?.isEmpty == false ? dayRule : nil
			self.day = try Self.positiveInt(container.decodeIfPresent(MultiType.self, forKey: .day)?.intValue)
			self.month = try Self.positiveInt(container.decodeIfPresent(MultiType.self, forKey: .month)?.intValue)
			self.year = try Self.positiveInt(container.decodeIfPresent(MultiType.self, forKey: .year)?.intValue)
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

	// MARK: - Methods

	/// Dolibarr stores `0` for an unset day, month or year
	private static func positiveInt(_ value: Int?) -> Int? {
		guard let value, value > 0 else { return nil }
		return value
	}

}
