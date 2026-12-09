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
//  DolibarrBOM.swift
//  SwiftDolibarr
//
//  Created by William Mead on 09/12/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr bill of materials (BOM).
///
/// Maps to the Dolibarr `BOM` object and its `/boms` REST API endpoint. A BOM lists the components,
/// ``lines``, consumed to make ``quantity`` of the product ``productId``, or, for a disassembly BOM,
/// the components obtained by taking it apart. Manufacturing orders, ``DolibarrMO``, are made from an enabled BOM.
///
/// ## Overview
///
/// A BOM goes through the ``status`` values of ``DolibarrObjectStatus/boms``:
/// draft, enabled (``DolibarrObjectStatus/validated``), then disabled (``DolibarrObjectStatus/bomDisabled``).
/// The validation date and user are read from ``CommonBusinessObject/dateValidated`` and ``CommonBusinessObject/validatedByUserId``.
///
/// ## Writing BOMs
///
/// The encoded body is used to create and modify a BOM:
/// - `POST /boms` requires ``ref``, ``label``, ``typeCode`` (`bomtype`), ``productId`` (`fk_product`),
///   ``quantity`` (`qty`) and the status, which are always sent. The body sends `"auto"` as the reference when ``ref`` is empty,
///   which gives a new draft a provisional reference.
/// - `PUT /boms/{id}` saves the same fields. Dolibarr refuses a provisional `(PROV…)` reference with a status other than draft:
///   the body then sends `"auto"`, which gives the BOM its final reference.
/// - `DELETE /boms/{id}` has no body.
///
/// The status is sent, as it is the only way to enable or disable a BOM before Dolibarr v23,
/// which adds the `POST /boms/{id}/validate` route. ``lines`` are never sent: they change through
/// the `/boms/{id}/lines` routes, see ``DolibarrBOMLine``.
///
/// Dolibarr doesn't compute the BOM costs in the API responses.
///
/// - Note: Requires the **BOM** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrBOMLine``
/// - SeeAlso: ``DolibarrMO``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrBOM: CommonBusinessObject {

	// MARK: - Properties

	/// BOM reference, provisional until the BOM is enabled
	///
	/// Send `"auto"` to let Dolibarr number the BOM.
	public var ref: String

	/// BOM label
	public var label: String

	/// BOM type code
	///
	/// - `"0"`: manufacturing, the lines are consumed to make the product
	/// - `"1"`: disassembly, taking the product apart gives the lines
	///
	/// - Mapped Dolibarr property: **bomtype**
	public var typeCode: String

	/// ID of the product made by the BOM
	///
	/// - Mapped Dolibarr property: **fk_product**
	public var productId: String

	/// BOM description
	public var description: String?

	/// Quantity of the product made with the line quantities, `1` by default
	///
	/// - Mapped Dolibarr property: **qty**
	public var quantity: String

	/// Estimated duration, in seconds
	public var duration: String?

	/// Default production warehouse ID
	///
	/// - Mapped Dolibarr property: **fk_warehouse**
	public var warehouseId: String?

	/// BOM PDF model name
	///
	/// - Mapped Dolibarr property: **model_pdf**
	public var pdfModel: String?

	/// BOM last generated main document path (read-only)
	///
	/// - Mapped Dolibarr property: **last_main_doc**
	public var lastMainDoc: String?

	/// BOM lines (read-only: they change through the line routes)
	public var lines: [DolibarrBOMLine]

	// Computed

	/// Whether the BOM takes the product apart instead of making it
	public var isDisassembly: Bool {
		typeCode == "1"
	}

	/// Quantity as a number, `0` when unparsable
	public var quantityValue: Double {
		Double(quantity) ?? 0
	}

	/// Estimated duration in seconds as a number, `nil` when missing or unparsable
	public var durationValue: Double? {
		guard let duration else { return nil }
		return Double(duration)
	}

	/// Associated BOM status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.boms.first(where: { $0.code == statusCode }) else {
			return .unknown
		}
		return status
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case ref
		case label
		case typeCode = "bomtype"
		case productId = "fk_product"
		case description
		case quantity = "qty"
		case duration
		case warehouseId = "fk_warehouse"
		case pdfModel = "model_pdf"
		case lastMainDoc = "last_main_doc"
		case lines
	}

	// MARK: - Inits

	public init(
		ref: String = "",
		label: String = "",
		typeCode: String = "0",
		productId: String = "",
		description: String? = nil,
		quantity: String = "1",
		duration: String? = nil,
		warehouseId: String? = nil,
		pdfModel: String? = nil,
		lastMainDoc: String? = nil,
		lines: [DolibarrBOMLine] = [],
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
		self.productId = productId
		self.description = description
		self.quantity = quantity
		self.duration = duration
		self.warehouseId = warehouseId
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
			self.label = try container.decodeIfPresent(MultiType.self, forKey: .label)?.stringValue ?? ""
			let typeCode = try container.decodeIfPresent(MultiType.self, forKey: .typeCode)?.stringValue ?? ""
			self.typeCode = typeCode.isEmpty ? "0" : typeCode
			self.productId = try container.decodeIdIfPresent(forKey: .productId) ?? ""
			let description = try container.decodeIfPresent(String.self, forKey: .description)
			self.description = description?.isEmpty == false ? description : nil
			self.quantity = try container.decodeIfPresent(MultiType.self, forKey: .quantity)?.stringValue ?? "1"
			self.duration = try Self.nonEmptyString(in: container, forKey: .duration)
			self.warehouseId = try container.decodeIdIfPresent(forKey: .warehouseId)
			self.pdfModel = try Self.nonEmptyString(in: container, forKey: .pdfModel)
			self.lastMainDoc = try Self.nonEmptyString(in: container, forKey: .lastMainDoc)
			self.lines = try container.decodeIfPresent([DolibarrBOMLine].self, forKey: .lines) ?? []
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

	public init(copying source: DolibarrBOM) {
		self.ref = source.ref
		self.label = source.label
		self.typeCode = source.typeCode
		self.productId = source.productId
		self.description = source.description
		self.quantity = source.quantity
		self.duration = source.duration
		self.warehouseId = source.warehouseId
		self.pdfModel = source.pdfModel
		self.lastMainDoc = source.lastMainDoc
		self.lines = source.lines
		super.init(copying: source)
	}

	// MARK: - Methods

	public func copy(_ source: DolibarrBOM) {
		self.ref = source.ref
		self.label = source.label
		self.typeCode = source.typeCode
		self.productId = source.productId
		self.description = source.description
		self.quantity = source.quantity
		self.duration = source.duration
		self.warehouseId = source.warehouseId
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
		hasher.combine(label)
		hasher.combine(typeCode)
		hasher.combine(productId)
		hasher.combine(optional: description)
		hasher.combine(quantity)
		hasher.combine(optional: duration)
		hasher.combine(optional: warehouseId)
		hasher.combine(optional: pdfModel)
		hasher.combine(optional: lastMainDoc)
		hasher.combine(lines)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrBOM else { return false }
		return ref == other.ref
		&& label == other.label
		&& typeCode == other.typeCode
		&& productId == other.productId
		&& description == other.description
		&& quantity == other.quantity
		&& duration == other.duration
		&& warehouseId == other.warehouseId
		&& pdfModel == other.pdfModel
		&& lastMainDoc == other.lastMainDoc
		&& lines == other.lines
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		// POST /boms requires ref, label, bomtype, fk_product, qty and status
		try container.encode(Self.autoNumberedRef(ref, statusCode: statusCode), forKey: .ref)
		try container.encode(label, forKey: .label)
		try container.encode(typeCode.isEmpty ? "0" : typeCode, forKey: .typeCode)
		try container.encode(productId, forKey: .productId)
		try container.encode(quantity.isEmpty ? "1" : quantity, forKey: .quantity)
		try container.encodeIfPresent(description, forKey: .description)
		try container.encodeIfPresentAndNotEmpty(duration, forKey: .duration)
		try container.encodeIfPresentAndNotEmpty(warehouseId, forKey: .warehouseId)
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		try super.encode(to: encoder)
		// The body is the only way to enable or disable a BOM before Dolibarr v23
		try encodeStatusCode(to: encoder)
	}

}
