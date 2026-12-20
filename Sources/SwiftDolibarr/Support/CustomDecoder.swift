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
//  CustomDecoder.swift
//  SwiftDolibarr
//
//  Created by William Mead on 05/11/2026.
//

import Foundation

/// Convenience decoding methods for values Dolibarr returns in several forms.
extension KeyedDecodingContainer {

	/// Decodes an optional ID returned as a string or a number, treating empty and zero values as unset.
	func decodeIdIfPresent(forKey key: KeyedDecodingContainer<K>.Key) throws -> String? {
		guard let id = try decodeIfPresent(MultiType.self, forKey: key)?.stringValue, !id.isEmpty, id != "0" else {
			return nil
		}
		return id
	}

	/// Decodes an optional Unix timestamp returned as a number or a numeric string, treating empty and zero values as unset.
	///
	/// Zero decodes as `nil` so that it round trips with `encodeIfPresentAndNotZero`, which doesn't send it.
	func decodeTimestampIfPresent(forKey key: KeyedDecodingContainer<K>.Key) throws -> Int? {
		guard let timestamp = try decodeIfPresent(MultiType.self, forKey: key)?.intValue, timestamp > 0 else {
			return nil
		}
		return timestamp
	}

	/// Decodes an optional string returned as a string or a number, treating an empty value as unset.
	func decodeNonEmptyStringIfPresent(forKey key: KeyedDecodingContainer<K>.Key) throws -> String? {
		guard let value = try decodeIfPresent(MultiType.self, forKey: key)?.stringValue, !value.isEmpty else {
			return nil
		}
		return value
	}

}
