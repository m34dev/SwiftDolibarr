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
//  DolibarrShipment.swift
//  SwiftDolibarr
//
//  Created by William Mead on 08/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr customer shipment, the Dolibarr `Expedition` object.
///
/// Maps to the Dolibarr `/shipments` REST API endpoint. Inherits the third party, reference,
/// totals, project and linked objects from ``CommonCommercialTransactionObject``. The totals are
/// computed by Dolibarr from the shipped quantities of the order lines, and are zero for a shipment
/// without an order.
///
/// ## Routes
///
/// - Dolibarr v18+: `GET /shipments`, `GET /shipments/{id}`, `POST /shipments`, `PUT /shipments/{id}`,
///   `DELETE /shipments/{id}`, `DELETE /shipments/{id}/lines/{lineid}`, `POST /shipments/{id}/validate`
///   and `POST /shipments/{id}/close`, which classifies the shipment as delivered.
///   An order's shipments are listed with `GET /orders/{id}/shipment`, and
///   `POST /orders/{id}/shipment/{warehouse_id}` ships a whole order from one warehouse.
/// - Dolibarr develop only: `GET /shipments/{id}/lines`, `POST /shipments/{id}/lines`,
///   `PUT /shipments/{id}/lines/{lineid}` and `POST /shipments/{id}/settodraft`, shipments without
///   an order when `SHIPMENT_STANDALONE` is enabled, and lots in the lines of `POST /shipments`.
///
/// ## Encoding
///
/// `POST /shipments` requires the third party, ``originType`` and ``originId``: `commande` and the
/// order ID. Both `origin_type`, required by the API, and `origin`, which Dolibarr v18 reads to link
/// the shipment to its order, are sent. The ``lines`` are only sent when creating a shipment
/// (``id`` empty): they change through the line routes.
///
/// Dolibarr reads the weight and dimensions under different names when creating and when updating,
/// so both are sent: `weight`, `sizeW`, `sizeH` and `sizeS` for `POST`, `trueWeight`, `trueWidth`,
/// `trueHeight` and `trueDepth` for `PUT`.
///
/// The status is never sent: it changes through the `validate`, `close` and `settodraft` routes.
///
/// - Note: Requires the **Expedition** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrShipmentLine``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrShipment: CommonCommercialTransactionObject {

	// MARK: - Properties

	// Required

	/// Shipment lines
	public var lines: [DolibarrShipmentLine]

	// Optional

	/// Shipment customer reference
	///
	/// - Mapped Dolibarr property: **ref_customer**, or **ref_client** (legacy)
	public var customerRef: String?

	/// Type of the shipped object, `commande` for an order
	///
	/// - Mapped Dolibarr property: **origin_type**, or **origin** (legacy)
	public var originType: String?

	/// ID of the shipped object, the order ID. Unset for a shipment without an order.
	///
	/// - Mapped Dolibarr property: **origin_id**
	public var originId: String?

	/// Shipping method ID, from the shipping methods dictionary
	///
	/// - Mapped Dolibarr property: **shipping_method_id**
	public var shippingMethodId: String?

	/// Shipping method code, e.g. `CATCH` or `TRANS` (read-only)
	///
	/// - Mapped Dolibarr property: **shipping_method**
	public var shippingMethodCode: String?

	/// Carrier tracking number
	///
	/// - Mapped Dolibarr property: **tracking_number**
	public var trackingNumber: String?

	/// Carrier tracking URL or HTML link, built by Dolibarr from the shipping method and the tracking number (read-only)
	///
	/// - Mapped Dolibarr property: **tracking_url**
	public var trackingUrl: String?

	/// Shipping date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_shipping**, or **date_expedition** (legacy)
	public var dateShipping: Int?

	/// Planned delivery date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_delivery**
	public var deliveryDate: Int?

	/// Package weight
	///
	/// - Mapped Dolibarr property: **trueWeight**, or **weight**
	public var weight: String?

	/// Package weight unit, a power of ten of kilograms, e.g. `0` for kg, `-3` for g
	///
	/// - Mapped Dolibarr property: **weight_units**
	public var weightUnits: String?

	/// Package width
	///
	/// - Mapped Dolibarr property: **trueWidth**, sent as **trueWidth** and **sizeW**
	public var width: String?

	/// Package height
	///
	/// - Mapped Dolibarr property: **trueHeight**, sent as **trueHeight** and **sizeH**
	public var height: String?

	/// Package depth
	///
	/// - Mapped Dolibarr property: **trueDepth**, sent as **trueDepth** and **sizeS**
	public var depth: String?

	/// Package width, height and depth unit, a power of ten of metres, e.g. `0` for m, `-2` for cm
	///
	/// - Mapped Dolibarr property: **size_units**
	public var sizeUnits: String?

	/// Delivery address contact ID
	///
	/// - Mapped Dolibarr property: **fk_delivery_address**
	public var deliveryAddressId: String?

	/// Incoterms ID, with the **Incoterms** module, only saved when creating
	///
	/// - Mapped Dolibarr property: **fk_incoterms**
	public var incotermsId: String?

	/// Incoterms location, with the **Incoterms** module, only saved when creating
	///
	/// - Mapped Dolibarr property: **location_incoterms**
	public var incotermsLocation: String?

	/// Shipment PDF model name
	///
	/// - Mapped Dolibarr property: **model_pdf**
	public var pdfModel: String?

	/// Shipment last generated main document path (read-only)
	///
	/// - Mapped Dolibarr property: **last_main_doc**
	public var lastMainDoc: String?

	/// Billed flag (read-only): `1` when the shipment is billed
	///
	/// - Mapped Dolibarr property: **billed**
	public var billed: String?

	// Computed

	/// Shipping date
	public var dateShipped: Date? {
		Self.date(from: dateShipping)
	}

	/// Planned delivery date
	public var dateDelivery: Date? {
		Self.date(from: deliveryDate)
	}

	/// Whether the shipment is billed
	public var isBilled: Bool {
		billed == "1"
	}

	/// Associated shipment status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.shipments.first(where: { $0.code == statusCode }) else { return .unknown }
		return status
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case lines
		case customerRef = "ref_customer"
		case customerRefLegacy = "ref_client"
		case originType = "origin_type"
		case originTypeLegacy = "origin"
		case originId = "origin_id"
		case shippingMethodId = "shipping_method_id"
		case shippingMethodCode = "shipping_method"
		case trackingNumber = "tracking_number"
		case trackingUrl = "tracking_url"
		case dateShipping = "date_shipping"
		case dateShippingLegacy = "date_expedition"
		case deliveryDate = "date_delivery"
		case weight = "trueWeight"
		case weightCreate = "weight"
		case weightUnits = "weight_units"
		case width = "trueWidth"
		case widthCreate = "sizeW"
		case height = "trueHeight"
		case heightCreate = "sizeH"
		case depth = "trueDepth"
		case depthCreate = "sizeS"
		case sizeUnits = "size_units"
		case deliveryAddressId = "fk_delivery_address"
		case incotermsId = "fk_incoterms"
		case incotermsLocation = "location_incoterms"
		case pdfModel = "model_pdf"
		case lastMainDoc = "last_main_doc"
		case billed
	}

	// MARK: - Inits

	public init(
		lines: [DolibarrShipmentLine] = [],
		customerRef: String? = nil,
		originType: String? = nil,
		originId: String? = nil,
		shippingMethodId: String? = nil,
		shippingMethodCode: String? = nil,
		trackingNumber: String? = nil,
		trackingUrl: String? = nil,
		dateShipping: Int? = nil,
		deliveryDate: Int? = nil,
		weight: String? = nil,
		weightUnits: String? = nil,
		width: String? = nil,
		height: String? = nil,
		depth: String? = nil,
		sizeUnits: String? = nil,
		deliveryAddressId: String? = nil,
		incotermsId: String? = nil,
		incotermsLocation: String? = nil,
		pdfModel: String? = nil,
		lastMainDoc: String? = nil,
		billed: String? = nil,
		thirdPartyId: String = "",
		statusCode: String = "0",
		ref: String = "",
		totalExclTax: String = "0.00",
		totalTax: String = "0.00",
		totalInclTax: String = "0.00",
		multicurrencyCode: String? = nil,
		projectId: String? = nil,
		id: String = "",
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil
	) {
		self.lines = lines
		self.customerRef = customerRef
		self.originType = originType
		self.originId = originId
		self.shippingMethodId = shippingMethodId
		self.shippingMethodCode = shippingMethodCode
		self.trackingNumber = trackingNumber
		self.trackingUrl = trackingUrl
		self.dateShipping = dateShipping
		self.deliveryDate = deliveryDate
		self.weight = weight
		self.weightUnits = weightUnits
		self.width = width
		self.height = height
		self.depth = depth
		self.sizeUnits = sizeUnits
		self.deliveryAddressId = deliveryAddressId
		self.incotermsId = incotermsId
		self.incotermsLocation = incotermsLocation
		self.pdfModel = pdfModel
		self.lastMainDoc = lastMainDoc
		self.billed = billed
		super.init(
			thirdPartyId: thirdPartyId,
			statusCode: statusCode,
			ref: ref,
			totalExclTax: totalExclTax,
			totalTax: totalTax,
			totalInclTax: totalInclTax,
			multicurrencyCode: multicurrencyCode,
			projectId: projectId,
			id: id,
			arrayOptions: arrayOptions,
			notePublic: notePublic,
			notePrivate: notePrivate
		)
	}

	public required init(from decoder: any Decoder) throws {
		do {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
			#endif
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.lines = try container.decodeIfPresent([DolibarrShipmentLine].self, forKey: .lines) ?? []
			self.customerRef = try Self.nonEmptyString(in: container, forKey: .customerRef)
				?? Self.nonEmptyString(in: container, forKey: .customerRefLegacy)
			self.originType = try Self.nonEmptyString(in: container, forKey: .originType)
				?? Self.nonEmptyString(in: container, forKey: .originTypeLegacy)
			self.originId = try container.decodeIdIfPresent(forKey: .originId)
			self.shippingMethodId = try container.decodeIdIfPresent(forKey: .shippingMethodId)
			self.shippingMethodCode = try Self.nonEmptyString(in: container, forKey: .shippingMethodCode)
			self.trackingNumber = try Self.nonEmptyString(in: container, forKey: .trackingNumber)
			self.trackingUrl = try Self.nonEmptyString(in: container, forKey: .trackingUrl)
			self.dateShipping = try container.decodeTimestampIfPresent(forKey: .dateShipping)
				?? container.decodeTimestampIfPresent(forKey: .dateShippingLegacy)
			self.deliveryDate = try container.decodeTimestampIfPresent(forKey: .deliveryDate)
			self.weight = try Self.nonEmptyString(in: container, forKey: .weight)
				?? Self.nonEmptyString(in: container, forKey: .weightCreate)
			self.weightUnits = try Self.nonEmptyString(in: container, forKey: .weightUnits)
			self.width = try Self.nonEmptyString(in: container, forKey: .width)
			self.height = try Self.nonEmptyString(in: container, forKey: .height)
			self.depth = try Self.nonEmptyString(in: container, forKey: .depth)
			self.sizeUnits = try Self.nonEmptyString(in: container, forKey: .sizeUnits)
			self.deliveryAddressId = try container.decodeIdIfPresent(forKey: .deliveryAddressId)
			self.incotermsId = try container.decodeIdIfPresent(forKey: .incotermsId)
			self.incotermsLocation = try Self.nonEmptyString(in: container, forKey: .incotermsLocation)
			self.pdfModel = try Self.nonEmptyString(in: container, forKey: .pdfModel)
			self.lastMainDoc = try Self.nonEmptyString(in: container, forKey: .lastMainDoc)
			self.billed = try container.decodeIfPresent(MultiType.self, forKey: .billed)?.stringValue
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

	public init(copying source: DolibarrShipment) {
		self.lines = source.lines
		self.customerRef = source.customerRef
		self.originType = source.originType
		self.originId = source.originId
		self.shippingMethodId = source.shippingMethodId
		self.shippingMethodCode = source.shippingMethodCode
		self.trackingNumber = source.trackingNumber
		self.trackingUrl = source.trackingUrl
		self.dateShipping = source.dateShipping
		self.deliveryDate = source.deliveryDate
		self.weight = source.weight
		self.weightUnits = source.weightUnits
		self.width = source.width
		self.height = source.height
		self.depth = source.depth
		self.sizeUnits = source.sizeUnits
		self.deliveryAddressId = source.deliveryAddressId
		self.incotermsId = source.incotermsId
		self.incotermsLocation = source.incotermsLocation
		self.pdfModel = source.pdfModel
		self.lastMainDoc = source.lastMainDoc
		self.billed = source.billed
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrShipment) {
		self.lines = source.lines
		self.customerRef = source.customerRef
		self.originType = source.originType
		self.originId = source.originId
		self.shippingMethodId = source.shippingMethodId
		self.shippingMethodCode = source.shippingMethodCode
		self.trackingNumber = source.trackingNumber
		self.trackingUrl = source.trackingUrl
		self.dateShipping = source.dateShipping
		self.deliveryDate = source.deliveryDate
		self.weight = source.weight
		self.weightUnits = source.weightUnits
		self.width = source.width
		self.height = source.height
		self.depth = source.depth
		self.sizeUnits = source.sizeUnits
		self.deliveryAddressId = source.deliveryAddressId
		self.incotermsId = source.incotermsId
		self.incotermsLocation = source.incotermsLocation
		self.pdfModel = source.pdfModel
		self.lastMainDoc = source.lastMainDoc
		self.billed = source.billed
		super.copy(source)
	}

	/// A non-empty string, decoded from a string or a number
	private static func nonEmptyString(in container: KeyedDecodingContainer<CodingKeys>, forKey key: CodingKeys) throws -> String? {
		guard let value = try container.decodeIfPresent(MultiType.self, forKey: key)?.stringValue, !value.isEmpty else {
			return nil
		}
		return value
	}

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(lines)
		hasher.combine(optional: customerRef)
		hasher.combine(optional: originType)
		hasher.combine(optional: originId)
		hasher.combine(optional: shippingMethodId)
		hasher.combine(optional: shippingMethodCode)
		hasher.combine(optional: trackingNumber)
		hasher.combine(optional: trackingUrl)
		hasher.combine(optional: dateShipping)
		hasher.combine(optional: deliveryDate)
		hasher.combine(optional: weight)
		hasher.combine(optional: weightUnits)
		hasher.combine(optional: width)
		hasher.combine(optional: height)
		hasher.combine(optional: depth)
		hasher.combine(optional: sizeUnits)
		hasher.combine(optional: deliveryAddressId)
		hasher.combine(optional: incotermsId)
		hasher.combine(optional: incotermsLocation)
		hasher.combine(optional: pdfModel)
		hasher.combine(optional: lastMainDoc)
		hasher.combine(optional: billed)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrShipment else { return false }
		return lines == other.lines
		&& customerRef == other.customerRef
		&& originType == other.originType
		&& originId == other.originId
		&& shippingMethodId == other.shippingMethodId
		&& shippingMethodCode == other.shippingMethodCode
		&& trackingNumber == other.trackingNumber
		&& trackingUrl == other.trackingUrl
		&& dateShipping == other.dateShipping
		&& deliveryDate == other.deliveryDate
		&& weight == other.weight
		&& weightUnits == other.weightUnits
		&& width == other.width
		&& height == other.height
		&& depth == other.depth
		&& sizeUnits == other.sizeUnits
		&& deliveryAddressId == other.deliveryAddressId
		&& incotermsId == other.incotermsId
		&& incotermsLocation == other.incotermsLocation
		&& pdfModel == other.pdfModel
		&& lastMainDoc == other.lastMainDoc
		&& billed == other.billed
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		// Lines are only read when creating: an update would overwrite them with plain arrays
		if id.isEmpty {
			try container.encode(lines, forKey: .lines)
		}
		try container.encodeIfPresent(customerRef, forKey: .customerRef)
		// origin_type is required by the API, origin is read by Dolibarr v18 to link the order
		try container.encodeIfPresentAndNotEmpty(originType, forKey: .originType)
		try container.encodeIfPresentAndNotEmpty(originType, forKey: .originTypeLegacy)
		try container.encodeIfPresentAndNotEmpty(originId, forKey: .originId)
		try container.encodeIfPresentAndNotEmpty(shippingMethodId, forKey: .shippingMethodId)
		try container.encodeIfPresent(trackingNumber, forKey: .trackingNumber)
		// v18 saves date_expedition, develop reads date_shipping first
		try container.encodeIfPresentAndNotZero(dateShipping, forKey: .dateShipping)
		try container.encodeIfPresentAndNotZero(dateShipping, forKey: .dateShippingLegacy)
		try container.encodeIfPresentAndNotZero(deliveryDate, forKey: .deliveryDate)
		// Create reads weight and sizeW, sizeH, sizeS; update reads trueWeight, trueWidth, trueHeight, trueDepth
		try container.encodeIfPresentAndNotEmpty(weight, forKey: .weight)
		try container.encodeIfPresentAndNotEmpty(weight, forKey: .weightCreate)
		try container.encodeIfPresentAndNotEmpty(weightUnits, forKey: .weightUnits)
		try container.encodeIfPresentAndNotEmpty(width, forKey: .width)
		try container.encodeIfPresentAndNotEmpty(width, forKey: .widthCreate)
		try container.encodeIfPresentAndNotEmpty(height, forKey: .height)
		try container.encodeIfPresentAndNotEmpty(height, forKey: .heightCreate)
		try container.encodeIfPresentAndNotEmpty(depth, forKey: .depth)
		try container.encodeIfPresentAndNotEmpty(depth, forKey: .depthCreate)
		try container.encodeIfPresentAndNotEmpty(sizeUnits, forKey: .sizeUnits)
		try container.encodeIfPresentAndNotEmpty(deliveryAddressId, forKey: .deliveryAddressId)
		try container.encodeIfPresentAndNotEmpty(incotermsId, forKey: .incotermsId)
		try container.encodeIfPresent(incotermsLocation, forKey: .incotermsLocation)
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		try super.encode(to: encoder)
	}

}
