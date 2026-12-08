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
//  DolibarrUserPermissionsShipment.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation

/// Shipment module permissions for a Dolibarr user.
///
/// Each permission is `1` when granted. A node Dolibarr doesn't return decodes as empty.
/// The computed properties read the rights the `/shipments` routes check.
/// Administrators pass these checks whatever their rights: check ``DolibarrUser/isAdmin`` too.
///
/// - Mapped Dolibarr property: **expedition**
/// - SeeAlso: ``DolibarrUserPermissions``
/// - SeeAlso: ``DolibarrShipment``
public struct DolibarrUserPermissionsShipment: Codable, Hashable {

	// MARK: - Properties

	public var lire: Int?
	public var creer: Int?
	public var supprimer: Int?

	/// Advanced shipment rights: `validate`, `send`
	///
	/// - Mapped Dolibarr property: **shipping_advance**
	public var shippingAdvance: [String: Int]

	/// Shipment export rights: `export`
	///
	/// - Mapped Dolibarr property: **shipment**
	public var shipment: [String: Int]

	// Computed

	/// Read shipments (**lire**)
	public var canReadShipments: Bool {
		lire == 1
	}

	/// Create and update shipments and their lines (**creer**)
	public var canCreateShipments: Bool {
		creer == 1
	}

	/// Validate, close and set back to draft shipments through the API, which checks **creer**.
	///
	/// With advanced permissions enabled, the Dolibarr web interface checks **shipping_advance** `validate` instead,
	/// read with ``shippingAdvance``.
	public var canValidateShipments: Bool {
		creer == 1
	}

	/// Delete shipments and their lines (**supprimer**)
	public var canDeleteShipments: Bool {
		supprimer == 1
	}

	/// Send shipments to customers by email, from the Dolibarr web interface (**shipping_advance** `send`)
	public var canSendShipments: Bool {
		shippingAdvance["send"] == 1
	}

	/// Export shipments, from the Dolibarr web interface (**shipment** `export`)
	public var canExportShipments: Bool {
		shipment["export"] == 1
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case lire
		case creer
		case supprimer
		case shippingAdvance = "shipping_advance"
		case shipment
	}

	// MARK: - Inits

	public init(
		lire: Int? = nil,
		creer: Int? = nil,
		supprimer: Int? = nil,
		shippingAdvance: [String: Int] = [:],
		shipment: [String: Int] = [:]
	) {
		self.lire = lire
		self.creer = creer
		self.supprimer = supprimer
		self.shippingAdvance = shippingAdvance
		self.shipment = shipment
	}

	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.lire = try container.decodeIfPresent(MultiType.self, forKey: .lire)?.intValue
		self.creer = try container.decodeIfPresent(MultiType.self, forKey: .creer)?.intValue
		self.supprimer = try container.decodeIfPresent(MultiType.self, forKey: .supprimer)?.intValue
		// Dolibarr only returns the nodes holding a granted right
		self.shippingAdvance = (try? container.decodeIfPresent([String: MultiType].self, forKey: .shippingAdvance))?
			.compactMapValues(\.intValue) ?? [:]
		self.shipment = (try? container.decodeIfPresent([String: MultiType].self, forKey: .shipment))?
			.compactMapValues(\.intValue) ?? [:]
	}

}
