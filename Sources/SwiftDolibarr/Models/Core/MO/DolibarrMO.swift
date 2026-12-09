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
//  DolibarrMO.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr manufacturing order (MO).
///
/// Maps to the Dolibarr `Mo` object and its `/mos` REST API endpoint. A manufacturing order makes
/// ``quantity`` of the product ``productId`` from a BOM, ``bomId``, or takes it apart for a disassembly order.
///
/// ## Overview
///
/// A manufacturing order goes through the ``status`` values of ``DolibarrObjectStatus/mos``:
/// draft, validated (to produce), in progress, then produced, or canceled.
/// The validation date is read from ``CommonBusinessObject/dateValidated``.
///
/// Dolibarr creates the ``lines`` from the BOM: the product to produce and the components to consume,
/// see ``DolibarrMOLine``. Consuming and producing go through `POST /mos/{id}/produceandconsume`,
/// see ``DolibarrMOProduction``, which changes the status.
///
/// ## Writing manufacturing orders
///
/// The encoded body is used to create and modify a manufacturing order:
/// - `POST /mos` requires ``ref``, ``typeCode`` (`mrptype`), ``productId`` (`fk_product`), ``quantity`` (`qty`) and the status,
///   which are always sent. Send ``bomId`` (`fk_bom`) for Dolibarr to create the lines from the BOM.
///   The body sends `"auto"` as the reference when ``ref`` is empty, which gives a new draft a provisional reference.
/// - `PUT /mos/{id}` saves the same fields. Dolibarr refuses a provisional `(PROV…)` reference with a status other than draft:
///   the body then sends `"auto"`, which gives the order its final reference.
/// - `DELETE /mos/{id}` has no body.
///
/// The status is sent, as it is the only way to validate a manufacturing order before Dolibarr v23,
/// which adds the `validate` and `confirmproduced` routes. As producing changes the status,
/// read the manufacturing order again before updating it. ``lines`` are never sent.
///
/// - Note: Requires the **MRP** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrMOLine``
/// - SeeAlso: ``DolibarrMOProduction``
/// - SeeAlso: ``DolibarrBOM``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrMO: CommonBusinessObject {

	// MARK: - Properties

	/// Manufacturing order reference, provisional until the order is validated
	///
	/// Send `"auto"` to let Dolibarr number the order.
	public var ref: String

	/// Manufacturing order label
	public var label: String?

	/// Manufacturing order type code
	///
	/// - `"0"`: manufacturing, the components are consumed to make the product
	/// - `"1"`: disassembly, taking the product apart gives the components
	///
	/// - Mapped Dolibarr property: **mrptype**
	public var typeCode: String

	/// ID of the BOM the order is made from, see ``DolibarrBOM``
	///
	/// - Mapped Dolibarr property: **fk_bom**
	public var bomId: String?

	/// ID of the product to produce
	///
	/// - Mapped Dolibarr property: **fk_product**
	public var productId: String

	/// Quantity to produce
	///
	/// - Mapped Dolibarr property: **qty**
	public var quantity: String

	/// Third party ID, such as the customer the order is made for
	///
	/// - Mapped Dolibarr property: **fk_soc**
	public var thirdPartyId: String?

	/// Project ID
	///
	/// - Mapped Dolibarr property: **fk_project**
	public var projectId: String?

	/// Production warehouse ID
	///
	/// - Mapped Dolibarr property: **fk_warehouse**
	public var warehouseId: String?

	/// Planned start date (Unix timestamp), unset for as soon as possible
	///
	/// - Mapped Dolibarr property: **date_start_planned**
	public var datePlannedStart: Int?

	/// Planned end date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_end_planned**
	public var datePlannedEnd: Int?

	/// ID of the line of the parent manufacturing order, for a child order made for a component (read-only)
	///
	/// - Mapped Dolibarr property: **fk_parent_line**
	public var parentLineId: String?

	/// Manufacturing order PDF model name
	///
	/// - Mapped Dolibarr property: **model_pdf**
	public var pdfModel: String?

	/// Manufacturing order last generated main document path (read-only)
	///
	/// - Mapped Dolibarr property: **last_main_doc**
	public var lastMainDoc: String?

	/// Manufacturing order lines (read-only: Dolibarr creates them from the BOM)
	public var lines: [DolibarrMOLine]

	// Computed

	/// Whether the order takes the product apart instead of making it
	public var isDisassembly: Bool {
		typeCode == "1"
	}

	/// Quantity to produce as a number, `0` when unparsable
	public var quantityValue: Double {
		Double(quantity) ?? 0
	}

	/// Planned start date
	public var datePlannedStarted: Date? {
		Self.date(from: datePlannedStart)
	}

	/// Planned end date
	public var datePlannedEnded: Date? {
		Self.date(from: datePlannedEnd)
	}

	/// Associated manufacturing order status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.mos.first(where: { $0.code == statusCode }) else {
			return .unknown
		}
		return status
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case ref
		case label
		case typeCode = "mrptype"
		case bomId = "fk_bom"
		case productId = "fk_product"
		case quantity = "qty"
		case thirdPartyId = "fk_soc"
		case projectId = "fk_project"
		case warehouseId = "fk_warehouse"
		case datePlannedStart = "date_start_planned"
		case datePlannedEnd = "date_end_planned"
		case parentLineId = "fk_parent_line"
		case pdfModel = "model_pdf"
		case lastMainDoc = "last_main_doc"
		case lines
	}

	// MARK: - Inits

	public init(
		ref: String = "",
		label: String? = nil,
		typeCode: String = "0",
		bomId: String? = nil,
		productId: String = "",
		quantity: String = "1",
		thirdPartyId: String? = nil,
		projectId: String? = nil,
		warehouseId: String? = nil,
		datePlannedStart: Int? = nil,
		datePlannedEnd: Int? = nil,
		parentLineId: String? = nil,
		pdfModel: String? = nil,
		lastMainDoc: String? = nil,
		lines: [DolibarrMOLine] = [],
		id: String = "",
		statusCode: String = "0",
		entityId: String? = nil,
		arrayOptions: [String: MultiType]? = nil,
		notePublic: String? = nil,
		notePrivate: String? = nil
	) {
		self.ref = ref
		self.label = label
		self.typeCode = typeCode
		self.bomId = bomId
		self.productId = productId
		self.quantity = quantity
		self.thirdPartyId = thirdPartyId
		self.projectId = projectId
		self.warehouseId = warehouseId
		self.datePlannedStart = datePlannedStart
		self.datePlannedEnd = datePlannedEnd
		self.parentLineId = parentLineId
		self.pdfModel = pdfModel
		self.lastMainDoc = lastMainDoc
		self.lines = lines
		super.init(
			id: id,
			statusCode: statusCode,
			entityId: entityId,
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
			self.ref = try container.decodeIfPresent(MultiType.self, forKey: .ref)?.stringValue ?? ""
			self.label = try Self.nonEmptyString(in: container, forKey: .label)
			let typeCode = try container.decodeIfPresent(MultiType.self, forKey: .typeCode)?.stringValue ?? ""
			self.typeCode = typeCode.isEmpty ? "0" : typeCode
			self.bomId = try container.decodeIdIfPresent(forKey: .bomId)
			self.productId = try container.decodeIdIfPresent(forKey: .productId) ?? ""
			self.quantity = try container.decodeIfPresent(MultiType.self, forKey: .quantity)?.stringValue ?? "1"
			self.thirdPartyId = try container.decodeIdIfPresent(forKey: .thirdPartyId)
			self.projectId = try container.decodeIdIfPresent(forKey: .projectId)
			self.warehouseId = try container.decodeIdIfPresent(forKey: .warehouseId)
			self.datePlannedStart = try container.decodeTimestampIfPresent(forKey: .datePlannedStart)
			self.datePlannedEnd = try container.decodeTimestampIfPresent(forKey: .datePlannedEnd)
			self.parentLineId = try container.decodeIdIfPresent(forKey: .parentLineId)
			self.pdfModel = try Self.nonEmptyString(in: container, forKey: .pdfModel)
			self.lastMainDoc = try Self.nonEmptyString(in: container, forKey: .lastMainDoc)
			self.lines = try container.decodeIfPresent([DolibarrMOLine].self, forKey: .lines) ?? []
			try super.init(from: decoder)
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logWithoutSignal("\(Self.self).init.decoded", level: .info, category: .api)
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

	public init(copying source: DolibarrMO) {
		self.ref = source.ref
		self.label = source.label
		self.typeCode = source.typeCode
		self.bomId = source.bomId
		self.productId = source.productId
		self.quantity = source.quantity
		self.thirdPartyId = source.thirdPartyId
		self.projectId = source.projectId
		self.warehouseId = source.warehouseId
		self.datePlannedStart = source.datePlannedStart
		self.datePlannedEnd = source.datePlannedEnd
		self.parentLineId = source.parentLineId
		self.pdfModel = source.pdfModel
		self.lastMainDoc = source.lastMainDoc
		self.lines = source.lines
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrMO) {
		self.ref = source.ref
		self.label = source.label
		self.typeCode = source.typeCode
		self.bomId = source.bomId
		self.productId = source.productId
		self.quantity = source.quantity
		self.thirdPartyId = source.thirdPartyId
		self.projectId = source.projectId
		self.warehouseId = source.warehouseId
		self.datePlannedStart = source.datePlannedStart
		self.datePlannedEnd = source.datePlannedEnd
		self.parentLineId = source.parentLineId
		self.pdfModel = source.pdfModel
		self.lastMainDoc = source.lastMainDoc
		self.lines = source.lines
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
		hasher.combine(ref)
		hasher.combine(optional: label)
		hasher.combine(typeCode)
		hasher.combine(optional: bomId)
		hasher.combine(productId)
		hasher.combine(quantity)
		hasher.combine(optional: thirdPartyId)
		hasher.combine(optional: projectId)
		hasher.combine(optional: warehouseId)
		hasher.combine(optional: datePlannedStart)
		hasher.combine(optional: datePlannedEnd)
		hasher.combine(optional: parentLineId)
		hasher.combine(optional: pdfModel)
		hasher.combine(optional: lastMainDoc)
		hasher.combine(lines)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrMO else { return false }
		return ref == other.ref
		&& label == other.label
		&& typeCode == other.typeCode
		&& bomId == other.bomId
		&& productId == other.productId
		&& quantity == other.quantity
		&& thirdPartyId == other.thirdPartyId
		&& projectId == other.projectId
		&& warehouseId == other.warehouseId
		&& datePlannedStart == other.datePlannedStart
		&& datePlannedEnd == other.datePlannedEnd
		&& parentLineId == other.parentLineId
		&& pdfModel == other.pdfModel
		&& lastMainDoc == other.lastMainDoc
		&& lines == other.lines
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		// POST /mos requires ref, mrptype, fk_product, qty and status
		try container.encode(Self.autoNumberedRef(ref, statusCode: statusCode), forKey: .ref)
		try container.encodeIfPresent(label, forKey: .label)
		try container.encode(typeCode.isEmpty ? "0" : typeCode, forKey: .typeCode)
		try container.encodeIfPresentAndNotEmpty(bomId, forKey: .bomId)
		try container.encode(productId, forKey: .productId)
		try container.encode(quantity.isEmpty ? "1" : quantity, forKey: .quantity)
		try container.encodeIfPresentAndNotEmpty(thirdPartyId, forKey: .thirdPartyId)
		try container.encodeIfPresentAndNotEmpty(projectId, forKey: .projectId)
		try container.encodeIfPresentAndNotEmpty(warehouseId, forKey: .warehouseId)
		try container.encodeIfPresentAndNotZero(datePlannedStart, forKey: .datePlannedStart)
		try container.encodeIfPresentAndNotZero(datePlannedEnd, forKey: .datePlannedEnd)
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		try super.encode(to: encoder)
		// The body is the only way to validate a manufacturing order before Dolibarr v23
		try encodeStatusCode(to: encoder)
	}

}
