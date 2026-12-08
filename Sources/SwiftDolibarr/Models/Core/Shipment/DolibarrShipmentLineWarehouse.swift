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
//  DolibarrShipmentLineWarehouse.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation

/// The quantity a ``DolibarrShipmentLine`` ships from one warehouse.
///
/// Read from the line's **details_entrepot** (read-only). Dolibarr groups the shipment lines
/// of the same order line into one line: when they ship from several warehouses, the line's
/// ``DolibarrShipmentLine/warehouseId`` is unset and each warehouse is listed here.
///
/// - SeeAlso: ``DolibarrShipmentLine``
public struct DolibarrShipmentLineWarehouse: Codable, Hashable, Sendable {

	// MARK: - Properties

	/// Warehouse ID
	///
	/// - Mapped Dolibarr property: **entrepot_id**
	public var warehouseId: String?

	/// Quantity shipped from the warehouse
	///
	/// - Mapped Dolibarr property: **qty_shipped**
	public var quantityShipped: String?

	/// ID of the shipment line in the database (`llx_expeditiondet`) for this warehouse
	///
	/// - Mapped Dolibarr property: **line_id**
	public var lineId: String?

	// Computed

	/// Quantity shipped from the warehouse as a number, `0` when missing or unparsable
	public var quantityShippedValue: Double {
		Double(quantityShipped ?? "") ?? 0
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case warehouseId = "entrepot_id"
		case quantityShipped = "qty_shipped"
		case lineId = "line_id"
	}

	// MARK: - Inits

	public init(
		warehouseId: String? = nil,
		quantityShipped: String? = nil,
		lineId: String? = nil
	) {
		self.warehouseId = warehouseId
		self.quantityShipped = quantityShipped
		self.lineId = lineId
	}

	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.warehouseId = try container.decodeIdIfPresent(forKey: .warehouseId)
		self.quantityShipped = try container.decodeIfPresent(MultiType.self, forKey: .quantityShipped)?.stringValue
		self.lineId = try container.decodeIdIfPresent(forKey: .lineId)
	}

}
