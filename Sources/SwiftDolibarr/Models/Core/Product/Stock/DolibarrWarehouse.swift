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
//  DolibarrWarehouse.swift
//  SwiftDolibarr
//
//  Created by William Mead on 02/07/2025.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr warehouse (stock location) object.
///
/// Maps to the Dolibarr `/warehouses` REST API endpoint. A warehouse
/// stores products and can have a parent warehouse via ``parentId``.
///
/// ## Overview
///
/// Includes location details such as address, city, and country,
/// along with a ``status`` indicating whether the warehouse is open, open
/// for internal stock operations only, or closed.
///
/// - Note: Requires the **Stock** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrStockMovement``
/// - SeeAlso: ``DolibarrProductStockWarehouse``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrWarehouse: CommonBusinessObject, Locatable {

	// MARK: - Properties

	// Required

	/// Warehouse label
	///
	/// - Mapped Dolibarr property: **label**
	public var label: String

	// Optional

	/// Parent warehouse ID
	///
	/// - Mapped Dolibarr property: **fk_parent**
	public var parentId: String?

	/// Associated project ID
	///
	/// - Mapped Dolibarr property: **fk_project**
	public var projectId: String?

	/// Warehouse description
	///
	/// - Mapped Dolibarr property: **description**
	public var description: String?

	/// Warehouse short location name
	///
	/// - Mapped Dolibarr property: **lieu**
	public var location: String?

	/// Warehouse street address
	///
	/// - Mapped Dolibarr property: **address**
	public var address: String?

	/// Warehouse postal code
	///
	/// - Mapped Dolibarr property: **zip**
	public var zipCode: String?

	/// Warehouse city
	///
	/// - Mapped Dolibarr property: **town**
	public var city: String?

	/// Warehouse country ID
	///
	/// - Mapped Dolibarr property: **country_id**
	public var countryId: String?

	/// Warehouse phone number
	///
	/// - Mapped Dolibarr property: **phone**
	public var phone: String?

	/// Warehouse country code, such as `FR`
	///
	/// Dolibarr v23+ doesn't return it. Dolibarr v22+ uses it to set the country when ``countryId`` isn't set.
	/// - Mapped Dolibarr property: **country_code**
	public var countryCode: String?

	/// Warehouse state or province ID
	///
	/// - Mapped Dolibarr property: **fk_departement** (Dolibarr v23+)
	public var stateId: String?

	/// Warehouse fax number
	///
	/// - Mapped Dolibarr property: **fax**
	public var fax: String?

	/// Warehouse barcode
	///
	/// - Mapped Dolibarr property: **barcode** (Dolibarr v23+)
	public var barcode: String?

	/// Warehouse barcode type ID
	///
	/// - Mapped Dolibarr property: **barcode_type** (Dolibarr v23+)
	public var barcodeType: String?

	/// Warehouse usage code: `1` for an internal warehouse, `2` for an external one
	///
	/// Dolibarr treats an unset usage as internal.
	/// - Mapped Dolibarr property: **warehouse_usage** (Dolibarr v23+)
	public var usageCode: String?

	/// Warehouse PDF model name
	///
	/// Dolibarr only saves it since v23.
	/// - Mapped Dolibarr property: **model_pdf**
	public var pdfModel: String?

	// Computed

	/// Whether the warehouse is external, such as a virtual warehouse or stock held outside the company
	public var isExternal: Bool {
		usageCode == "2"
	}

	/// Associated warehouse status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.warehouses.first(where: { $0.code == statusCode }) else { return .unknown }
		return status
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case label
		case parentId = "fk_parent"
		case projectId = "fk_project"
		case description
		case location = "lieu"
		case address
		case zipCode = "zip"
		case city = "town"
		case countryId = "country_id"
		case phone
		case countryCode = "country_code"
		case stateId = "fk_departement"
		case fax
		case barcode
		case barcodeType = "barcode_type"
		case usageCode = "warehouse_usage"
		case pdfModel = "model_pdf"
	}

	// MARK: - Inits

	public init(
		label: String = "",
		parentId: String? = nil,
		projectId: String? = nil,
		description: String? = nil,
		location: String? = nil,
		address: String? = nil,
		zipCode: String? = nil,
		city: String? = nil,
		countryId: String? = nil,
		phone: String? = nil,
		countryCode: String? = nil,
		stateId: String? = nil,
		fax: String? = nil,
		barcode: String? = nil,
		barcodeType: String? = nil,
		usageCode: String? = nil,
		pdfModel: String? = nil,
		id: String = "",
		statusCode: String = "",
		entityId: String? = nil,
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil,
		creationTimestamp: Int? = nil,
		modificationTimestamp: Int? = nil,
		validationTimestamp: Int? = nil,
		creationUserId: String? = nil,
		modificationUserId: String? = nil,
		validationUserId: String? = nil
	) {
		self.label = label
		self.parentId = parentId
		self.projectId = projectId
		self.description = description
		self.location = location
		self.address = address
		self.zipCode = zipCode
		self.city = city
		self.countryId = countryId
		self.phone = phone
		self.countryCode = countryCode
		self.stateId = stateId
		self.fax = fax
		self.barcode = barcode
		self.barcodeType = barcodeType
		self.usageCode = usageCode
		self.pdfModel = pdfModel
		super.init(
			id: id,
			statusCode: statusCode,
			entityId: entityId,
			arrayOptions: arrayOptions,
			notePublic: notePublic,
			notePrivate: notePrivate,
			creationTimestamp: creationTimestamp,
			modificationTimestamp: modificationTimestamp,
			validationTimestamp: validationTimestamp,
			creationUserId: creationUserId,
			modificationUserId: modificationUserId,
			validationUserId: validationUserId
		)
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.label = try container.decode(MultiType.self, forKey: .label).stringValue
			self.parentId = try container.decodeIdIfPresent(forKey: .parentId)
			self.projectId = try container.decodeIdIfPresent(forKey: .projectId)
			self.description = try container.decodeIfPresent(MultiType.self, forKey: .description)?.stringValue
			self.location = try container.decodeIfPresent(MultiType.self, forKey: .location)?.stringValue
			self.address = try container.decodeIfPresent(MultiType.self, forKey: .address)?.stringValue
			self.zipCode = try container.decodeIfPresent(MultiType.self, forKey: .zipCode)?.stringValue
			self.city = try container.decodeIfPresent(MultiType.self, forKey: .city)?.stringValue
			self.countryId = try container.decodeIdIfPresent(forKey: .countryId)
			self.phone = try container.decodeIfPresent(MultiType.self, forKey: .phone)?.stringValue
			self.countryCode = try container.decodeNonEmptyStringIfPresent(forKey: .countryCode)
			self.stateId = try container.decodeIdIfPresent(forKey: .stateId)
			self.fax = try container.decodeIfPresent(MultiType.self, forKey: .fax)?.stringValue
			self.barcode = try container.decodeNonEmptyStringIfPresent(forKey: .barcode)
			self.barcodeType = try container.decodeIdIfPresent(forKey: .barcodeType)
			self.usageCode = try container.decodeIdIfPresent(forKey: .usageCode)
			self.pdfModel = try container.decodeNonEmptyStringIfPresent(forKey: .pdfModel)
			try super.init(from: decoder)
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

	public init(copying source: DolibarrWarehouse) {
		self.label = source.label
		self.parentId = source.parentId
		self.projectId = source.projectId
		self.description = source.description
		self.location = source.location
		self.address = source.address
		self.zipCode = source.zipCode
		self.city = source.city
		self.countryId = source.countryId
		self.phone = source.phone
		self.countryCode = source.countryCode
		self.stateId = source.stateId
		self.fax = source.fax
		self.barcode = source.barcode
		self.barcodeType = source.barcodeType
		self.usageCode = source.usageCode
		self.pdfModel = source.pdfModel
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrWarehouse) {
		self.label = source.label
		self.parentId = source.parentId
		self.projectId = source.projectId
		self.description = source.description
		self.location = source.location
		self.address = source.address
		self.zipCode = source.zipCode
		self.city = source.city
		self.countryId = source.countryId
		self.phone = source.phone
		self.countryCode = source.countryCode
		self.stateId = source.stateId
		self.fax = source.fax
		self.barcode = source.barcode
		self.barcodeType = source.barcodeType
		self.usageCode = source.usageCode
		self.pdfModel = source.pdfModel
		super.copy(source)
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(label)
		hasher.combine(optional: parentId)
		hasher.combine(optional: projectId)
		hasher.combine(optional: description)
		hasher.combine(optional: location)
		hasher.combine(optional: address)
		hasher.combine(optional: zipCode)
		hasher.combine(optional: city)
		hasher.combine(optional: countryId)
		hasher.combine(optional: phone)
		hasher.combine(optional: countryCode)
		hasher.combine(optional: stateId)
		hasher.combine(optional: fax)
		hasher.combine(optional: barcode)
		hasher.combine(optional: barcodeType)
		hasher.combine(optional: usageCode)
		hasher.combine(optional: pdfModel)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrWarehouse else { return false }
		return label == other.label
		&& parentId == other.parentId
		&& projectId == other.projectId
		&& description == other.description
		&& location == other.location
		&& address == other.address
		&& zipCode == other.zipCode
		&& city == other.city
		&& countryId == other.countryId
		&& phone == other.phone
		&& countryCode == other.countryCode
		&& stateId == other.stateId
		&& fax == other.fax
		&& barcode == other.barcode
		&& barcodeType == other.barcodeType
		&& usageCode == other.usageCode
		&& pdfModel == other.pdfModel
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encodeIfNotEmpty(label, forKey: .label)
		try container.encodeIfPresent(parentId, forKey: .parentId)
		try container.encodeIfPresent(projectId, forKey: .projectId)
		try container.encodeIfPresent(location, forKey: .location)
		try container.encodeIfPresent(description, forKey: .description)
		try container.encodeIfPresent(address, forKey: .address)
		try container.encodeIfPresent(zipCode, forKey: .zipCode)
		try container.encodeIfPresent(city, forKey: .city)
		try container.encodeIfPresent(phone, forKey: .phone)
		try container.encodeIfPresent(countryId, forKey: .countryId)
		try container.encodeIfPresent(countryCode, forKey: .countryCode)
		try container.encodeIfPresent(stateId, forKey: .stateId)
		try container.encodeIfPresent(fax, forKey: .fax)
		try container.encodeIfPresent(barcode, forKey: .barcode)
		try container.encodeIfPresent(barcodeType, forKey: .barcodeType)
		try container.encodeIfPresent(usageCode, forKey: .usageCode)
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		// No status routes: open or closed is set through the body. Dolibarr v18 reads only `statut`
		try encodeStatusCode(to: encoder, includingLegacyKey: true)
		try super.encode(to: encoder)
	}

}
