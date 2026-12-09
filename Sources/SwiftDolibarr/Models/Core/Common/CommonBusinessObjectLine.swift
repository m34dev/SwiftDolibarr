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
//  CommonBusinessObjectLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/02/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// Base class for all Dolibarr business object line items.
///
/// Provides shared ``id``, ``rang`` (sort order), and ``arrayOptions``
/// (extra fields) properties with coding logic. Subclasses add
/// domain-specific line item fields.
///
/// - SeeAlso: ``CommonCommercialTransactionObjectLine``
/// - SeeAlso: ``DolibarrInterventionLine``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public class CommonBusinessObjectLine: Equatable, Hashable, Codable, DolibarrObject {

	// MARK: - Properties

	// Required

	/// Business object line ID
	public var id: String

	/// Business object line sort order
	public var rang: String

	// Optional

	/// Business object line extra fields
	///
	/// - Mapped Dolibarr property: **array_options**
	public var arrayOptions: [String: MultiType]?

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case id
		case rang
		case arrayOptions = "array_options"
	}

	// MARK: - Inits

	public init(
		id: String = "",
		rang: String = "",
		arrayOptions: [String: MultiType]? = nil
	) {
		self.id = id
		self.rang = rang
		self.arrayOptions = arrayOptions
	}

	public required init(from decoder: Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			// Lines fetched with fetchLinesCommon, such as BOM and MO lines, return a numeric id and rang
			id = try container.decode(MultiType.self, forKey: .id).stringValue
			rang = try container.decodeIfPresent(MultiType.self, forKey: .rang)?.stringValue ?? ""
			if let dictArrayOptions = try? container.decode([String: MultiType].self, forKey: .arrayOptions) {
				self.arrayOptions = Dictionary(
					uniqueKeysWithValues: dictArrayOptions.map { key, value in
						(key.hasPrefix("options_") ? String(key.dropFirst("options_".count)) : key, value)
					}
				)
			} else {
				self.arrayOptions = nil
			}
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

    public init(copying source: CommonBusinessObjectLine) {
        self.id = source.id
        self.rang = source.rang
        self.arrayOptions = source.arrayOptions
    }

    // MARK: - Methods

    public func copy(_ source: CommonBusinessObjectLine) {
        self.id = source.id
        self.rang = source.rang
        self.arrayOptions = source.arrayOptions
    }

	// MARK: - Protocol methods

	public func hash(into hasher: inout Hasher) {
		hasher.combine(id)
		hasher.combine(rang)
		hasher.combine(optional: arrayOptions)
	}

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotEmpty(id, forKey: .id)
		// An empty sort order isn't sent, so Dolibarr picks the position of a new line, appending it on v23+
		try container.encodeIfNotEmpty(rang, forKey: .rang)
		try container.encodeIfPresent(arrayOptions, forKey: .arrayOptions)
	}

	/// Value equality used by ``==``.
	///
	/// `==` is static and cannot be overridden, so subclasses that override
	/// `hash(into:)` must also override this method to compare the same fields
	/// and call `super`, keeping equal objects' hashes equal.
	public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		type(of: self) == type(of: other)
		&& id == other.id
		&& rang == other.rang
		&& arrayOptions == other.arrayOptions
	}

	static public func == (lhs: CommonBusinessObjectLine, rhs: CommonBusinessObjectLine) -> Bool {
		lhs.isEqual(to: rhs)
	}

}
