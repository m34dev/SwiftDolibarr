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
//  DolibarrShipmentLineBatch.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation

/// A lot or serial number shipped on a ``DolibarrShipmentLine``.
///
/// Read from the line's **detail_batch**, the Dolibarr `ExpeditionLineBatch` object, when the
/// **Lots / Serial numbers** module is enabled and the product is managed in lots.
///
/// The encoded body only sends the stock record of the lot, ``originStockId``, and its ``quantity``,
/// which Dolibarr develop reads in the lines of `POST /shipments`. Released versions up to v22 ignore it.
///
/// - SeeAlso: ``DolibarrShipmentLine``
public struct DolibarrShipmentLineBatch: Codable, Hashable, Sendable {

	// MARK: - Properties

	/// Lot line ID (read-only)
	public var id: String?

	/// Lot or serial number (read-only)
	///
	/// - Mapped Dolibarr property: **batch**
	public var batch: String?

	/// Shipped quantity of the lot
	///
	/// - Mapped Dolibarr property: **qty**
	public var quantity: String?

	/// ID of the product lot stock record the lot is taken from (`llx_product_batch`)
	///
	/// - Mapped Dolibarr property: **fk_origin_stock**
	public var originStockId: String?

	/// ID of the warehouse the lot is taken from (read-only)
	///
	/// - Mapped Dolibarr property: **fk_warehouse**, or **entrepot_id** (legacy)
	public var warehouseId: String?

	/// Sell-by date (Unix timestamp, read-only)
	///
	/// - Mapped Dolibarr property: **sellby**
	public var sellBy: Int?

	/// Eat-by date (Unix timestamp, read-only)
	///
	/// - Mapped Dolibarr property: **eatby**
	public var eatBy: Int?

	// Computed

	/// Shipped quantity of the lot as a number, `0` when missing or unparsable
	public var quantityValue: Double {
		Double(quantity ?? "") ?? 0
	}

	/// Sell-by date
	public var sellByDate: Date? {
		guard let sellBy, sellBy > 0 else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(sellBy))
	}

	/// Eat-by date
	public var eatByDate: Date? {
		guard let eatBy, eatBy > 0 else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(eatBy))
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case id
		case batch
		case quantity = "qty"
		case originStockId = "fk_origin_stock"
		case warehouseId = "fk_warehouse"
		case warehouseIdLegacy = "entrepot_id"
		case sellBy = "sellby"
		case eatBy = "eatby"
	}

	// MARK: - Inits

	public init(
		id: String? = nil,
		batch: String? = nil,
		quantity: String? = nil,
		originStockId: String? = nil,
		warehouseId: String? = nil,
		sellBy: Int? = nil,
		eatBy: Int? = nil
	) {
		self.id = id
		self.batch = batch
		self.quantity = quantity
		self.originStockId = originStockId
		self.warehouseId = warehouseId
		self.sellBy = sellBy
		self.eatBy = eatBy
	}

	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.id = try container.decodeIdIfPresent(forKey: .id)
		self.batch = try container.decodeIfPresent(MultiType.self, forKey: .batch)?.stringValue
		self.quantity = try container.decodeIfPresent(MultiType.self, forKey: .quantity)?.stringValue
		self.originStockId = try container.decodeIdIfPresent(forKey: .originStockId)
		// Dolibarr v18 has no fk_warehouse on a shipped lot
		self.warehouseId = try container.decodeIdIfPresent(forKey: .warehouseId)
			?? container.decodeIdIfPresent(forKey: .warehouseIdLegacy)
		self.sellBy = try container.decodeTimestampIfPresent(forKey: .sellBy)
		self.eatBy = try container.decodeTimestampIfPresent(forKey: .eatBy)
	}

	// MARK: - Protocol methods

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfPresentAndNotEmpty(originStockId, forKey: .originStockId)
		try container.encodeIfPresentAndNotEmpty(quantity, forKey: .quantity)
	}

}
