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
//  DolibarrMOProductionLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//

import Foundation

/// A line of a manufacturing order production: a quantity to consume or produce, and its warehouse.
///
/// Encoded in ``DolibarrMOProduction/toConsume`` and ``DolibarrMOProduction/toProduce``.
///
/// - SeeAlso: ``DolibarrMOProduction``
public struct DolibarrMOProductionLine: Encodable, Hashable, Sendable {

	// MARK: - Properties

	/// ID of the line to consume or to produce, ``DolibarrMOLine``, from Dolibarr v19.
	/// Dolibarr v18 reads the product ID instead.
	///
	/// - Mapped Dolibarr property: **objectid**
	public var objectId: String

	/// Quantity consumed or produced
	///
	/// - Mapped Dolibarr property: **qty**
	public var quantity: String

	/// Warehouse ID of the stock movement, required unless the line disables the stock change
	///
	/// - Mapped Dolibarr property: **fk_warehouse**
	public var warehouseId: String?

	/// Unit price of a produced product, for its stock value, only used when greater than `0`
	///
	/// - Mapped Dolibarr property: **pricetoproduce**
	public var priceToProduce: String?

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case objectId = "objectid"
		case quantity = "qty"
		case warehouseId = "fk_warehouse"
		case priceToProduce = "pricetoproduce"
	}

	// MARK: - Inits

	public init(
		objectId: String,
		quantity: String,
		warehouseId: String? = nil,
		priceToProduce: String? = nil
	) {
		self.objectId = objectId
		self.quantity = quantity
		self.warehouseId = warehouseId
		self.priceToProduce = priceToProduce
	}

	// MARK: - Protocol methods

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(objectId, forKey: .objectId)
		try container.encode(quantity, forKey: .quantity)
		try container.encodeIfPresentAndNotEmpty(warehouseId, forKey: .warehouseId)
		try container.encodeIfPresentAndNotEmpty(priceToProduce, forKey: .priceToProduce)
	}

}
