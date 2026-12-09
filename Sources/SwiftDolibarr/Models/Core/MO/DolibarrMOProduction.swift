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
//  DolibarrMOProduction.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//

import Foundation

/// The body of a manufacturing order production, to consume components and produce products.
///
/// Encoded as the body of `POST /mos/{id}/produceandconsume`, which needs the `write` MRP right.
/// Dolibarr records each line of ``toConsume`` and ``toProduce`` as a consumed or produced
/// ``DolibarrMOLine``, with a stock movement labelled ``inventoryLabel`` and coded ``inventoryCode``,
/// and sets the manufacturing order in progress, or produced with ``autoClose`` once everything is produced.
///
/// Dolibarr v18 only processes the body when both ``toConsume`` and ``toProduce`` have lines.
/// The route doesn't handle products with lots or serial numbers.
///
/// - SeeAlso: ``DolibarrMO``
/// - SeeAlso: ``DolibarrMOProductionLine``
public struct DolibarrMOProduction: Encodable, Hashable, Sendable {

	// MARK: - Properties

	/// Label of the stock movements, required
	///
	/// - Mapped Dolibarr property: **inventorylabel**
	public var inventoryLabel: String

	/// Code of the stock movements, required
	///
	/// - Mapped Dolibarr property: **inventorycode**
	public var inventoryCode: String

	/// Whether Dolibarr sets the manufacturing order produced once all its products are produced, `true` by default
	///
	/// - Mapped Dolibarr property: **autoclose**, sent as `1` or `0`
	public var autoClose: Bool

	/// Components to consume
	///
	/// - Mapped Dolibarr property: **arraytoconsume**
	public var toConsume: [DolibarrMOProductionLine]

	/// Products to produce
	///
	/// - Mapped Dolibarr property: **arraytoproduce**
	public var toProduce: [DolibarrMOProductionLine]

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case inventoryLabel = "inventorylabel"
		case inventoryCode = "inventorycode"
		case autoClose = "autoclose"
		case toConsume = "arraytoconsume"
		case toProduce = "arraytoproduce"
	}

	// MARK: - Inits

	public init(
		inventoryLabel: String,
		inventoryCode: String,
		autoClose: Bool = true,
		toConsume: [DolibarrMOProductionLine] = [],
		toProduce: [DolibarrMOProductionLine] = []
	) {
		self.inventoryLabel = inventoryLabel
		self.inventoryCode = inventoryCode
		self.autoClose = autoClose
		self.toConsume = toConsume
		self.toProduce = toProduce
	}

	// MARK: - Protocol methods

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(inventoryLabel, forKey: .inventoryLabel)
		try container.encode(inventoryCode, forKey: .inventoryCode)
		try container.encode(autoClose ? 1 : 0, forKey: .autoClose)
		try container.encode(toConsume, forKey: .toConsume)
		try container.encode(toProduce, forKey: .toProduce)
	}

}
