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
//  DolibarrOrder.swift
//  SwiftDolibarr
//
//  Created by William Mead on 18/01/2026.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A Dolibarr order object.
///
/// Maps to the Dolibarr `/orders` REST API endpoint. Inherits common commercial
/// transaction properties such as third-party ID, totals, and status from
/// ``CommonCommercialTransactionObject``.
///
/// ## Overview
///
/// Each order has a ``status``, an array of ``DolibarrOrderLine`` items,
/// and optional delivery, payment, shipping, incoterms and multicurrency details.
///
/// ## Encoding
///
/// `POST /orders` requires the third party and the order date. Dolibarr computes the local tax
/// and multicurrency totals, and fills the payment, availability and source reason codes and the
/// incoterms label from their IDs: these are sent back unchanged and ignored. ``billed`` changes
/// through `POST /orders/{id}/setinvoiced`, and ``orderMethodId``, ``deliveryAddressId`` and the
/// incoterms are only saved when creating the order.
///
/// - Note: Requires the **Commande** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrOrderLine``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrOrder: CommonCommercialTransactionObject {

	// MARK: - Properties

	// Required

	/// Order lines
	public var lines: [DolibarrOrderLine]

	// Optional

	/// Order client reference
	///
	/// - Mapped Dolibarr property: **ref_client**
	public var clientRef: String?

	/// Order creation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_creation**
	public var dateCreation: Int?

	/// Order date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date**
	public var dateOrder: Int?

	/// Order validation date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **date_validation**
	public var dateValidation: Int?

	/// Order delivery date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **delivery_date**
	public var deliveryDate: Int?

	/// Order PDF model name
	///
	/// - Mapped Dolibarr property: **model_pdf**
	public var pdfModel: String?

	/// Order last generated main document path
	///
	/// - Mapped Dolibarr property: **last_main_doc**
	public var lastMainDoc: String?

	/// Order author user ID
	///
	/// - Mapped Dolibarr property: **user_author_id**
	public var userAuthorId: String?

	/// Order payment method ID
	///
	/// - Mapped Dolibarr property: **mode_reglement_id**
	public var paymentMethodId: String?

	/// Order payment terms ID
	///
	/// - Mapped Dolibarr property: **cond_reglement_id**
	public var paymentTermsId: String?

	/// Order availability ID
	///
	/// - Mapped Dolibarr property: **availability_id**
	public var availabilityId: String?

	/// Order shipping method ID
	///
	/// - Mapped Dolibarr property: **shipping_method_id**
	public var shippingMethodId: String?

	/// Order source reason ID
	///
	/// - Mapped Dolibarr property: **demand_reason_id**
	public var sourceReasonId: String?

	/// Order external contact IDs
	///
	/// - Mapped Dolibarr property: **contacts_ids**
	public var externalContactIds: [String]?

	/// Order external reference, set by an external system
	///
	/// - Mapped Dolibarr property: **ref_ext**
	public var refExt: String?

	/// Order input method ID, how the order was received (see ``DolibarrOrderingMethod``), only saved when creating
	///
	/// - Mapped Dolibarr property: **source**
	public var orderMethodId: String?

	/// Whether the order has been billed, `1` when billed, set through the `setinvoiced` route
	///
	/// - Mapped Dolibarr property: **billed**
	public var billed: String?

	/// Order signature status code: `0` not signed, `1` signed by sender, `2` signed by receiver, `9` signed by all
	///
	/// - Mapped Dolibarr property: **signed_status**
	public var signedStatusCode: String?

	/// Order total of local tax 1, computed by Dolibarr
	///
	/// - Mapped Dolibarr property: **total_localtax1**
	public var totalLocalTax1: String?

	/// Order total of local tax 2, computed by Dolibarr
	///
	/// - Mapped Dolibarr property: **total_localtax2**
	public var totalLocalTax2: String?

	/// Order payment method code, read only
	///
	/// - Mapped Dolibarr property: **mode_reglement_code**
	public var paymentMethodCode: String?

	/// Order payment terms code, read only
	///
	/// - Mapped Dolibarr property: **cond_reglement_code**
	public var paymentTermsCode: String?

	/// Order deposit percentage, for payment terms with a deposit
	///
	/// - Mapped Dolibarr property: **deposit_percent**
	public var depositPercent: String?

	/// Order default bank account ID
	///
	/// - Mapped Dolibarr property: **fk_account**
	public var bankAccountId: String?

	/// Order availability code, read only
	///
	/// - Mapped Dolibarr property: **availability_code**
	public var availabilityCode: String?

	/// Order source reason code, read only
	///
	/// - Mapped Dolibarr property: **demand_reason_code**
	public var sourceReasonCode: String?

	/// Order default warehouse ID, with the **Stock** module
	///
	/// - Mapped Dolibarr property: **warehouse_id**
	public var warehouseId: String?

	/// Order delivery address contact ID, only saved when creating and not returned by the API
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

	/// Incoterms label, with the **Incoterms** module, read only
	///
	/// - Mapped Dolibarr property: **label_incoterms**
	public var incotermsLabel: String?

	/// Key of the module that generated the order, e.g. `takepos`
	///
	/// - Mapped Dolibarr property: **module_source**
	public var moduleSource: String?

	/// Key of the point of sale terminal that generated the order
	///
	/// - Mapped Dolibarr property: **pos_source**
	public var posSource: String?

	/// Order currency exchange rate, with the **Multicurrency** module
	///
	/// - Mapped Dolibarr property: **multicurrency_tx**
	public var multicurrencyRate: String?

	/// Order total excluding tax in the order currency, computed by Dolibarr
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ht**
	public var multicurrencyTotalExclTax: String?

	/// Order total tax in the order currency, computed by Dolibarr
	///
	/// - Mapped Dolibarr property: **multicurrency_total_tva**
	public var multicurrencyTotalTax: String?

	/// Order total including tax in the order currency, computed by Dolibarr
	///
	/// - Mapped Dolibarr property: **multicurrency_total_ttc**
	public var multicurrencyTotalInclTax: String?

	// Computed

	/// ID of the user who created the order
	override public var createdByUserId: String? {
		super.createdByUserId ?? Self.userId(userAuthorId)
	}

	/// Order creation date
	override public var dateCreated: Date? {
		Self.date(from: dateCreation) ?? super.dateCreated
	}

	/// Order date
	public var dateOrdered: Date? {
		guard let dateOrder else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(dateOrder))
	}

	/// Order validation date
	override public var dateValidated: Date? {
		Self.date(from: dateValidation) ?? super.dateValidated
	}

	/// Order planned delivery date
	public var dateDelivery: Date? {
		guard let deliveryDate else { return nil }
		return Date(timeIntervalSince1970: TimeInterval(deliveryDate))
	}

	/// Associated order status type
	override public var status: DolibarrObjectStatus {
		guard let status = DolibarrObjectStatus.orders.first(where: { $0.code == statusCode }) else { return .unknown }
		return status
	}

	// MARK: - Enums

	enum CodingKeys: String, CodingKey {
		case lines
		case clientRef = "ref_client"
		case dateCreation = "date_creation"
		case dateOrder = "date"
		case dateValidation = "date_validation"
		case deliveryDate = "delivery_date"
		case pdfModel = "model_pdf"
		case lastMainDoc = "last_main_doc"
		case userAuthorId = "user_author_id"
		case paymentMethodId = "mode_reglement_id"
		case paymentTermsId = "cond_reglement_id"
		case availabilityId = "availability_id"
		case shippingMethodId = "shipping_method_id"
		case sourceReasonId = "demand_reason_id"
		case externalContactIds = "contacts_ids"
		case refExt = "ref_ext"
		case orderMethodId = "source"
		case billed
		case signedStatusCode = "signed_status"
		case totalLocalTax1 = "total_localtax1"
		case totalLocalTax2 = "total_localtax2"
		case paymentMethodCode = "mode_reglement_code"
		case paymentTermsCode = "cond_reglement_code"
		case depositPercent = "deposit_percent"
		case bankAccountId = "fk_account"
		case availabilityCode = "availability_code"
		case sourceReasonCode = "demand_reason_code"
		case warehouseId = "warehouse_id"
		case deliveryAddressId = "fk_delivery_address"
		case incotermsId = "fk_incoterms"
		case incotermsLocation = "location_incoterms"
		case incotermsLabel = "label_incoterms"
		case moduleSource = "module_source"
		case posSource = "pos_source"
		case multicurrencyRate = "multicurrency_tx"
		case multicurrencyTotalExclTax = "multicurrency_total_ht"
		case multicurrencyTotalTax = "multicurrency_total_tva"
		case multicurrencyTotalInclTax = "multicurrency_total_ttc"
	}

	// MARK: - Inits

	public init(
		lines: [DolibarrOrderLine] = [],
		clientRef: String? = nil,
		dateCreation: Int? = nil,
		dateOrder: Int? = nil,
		dateValidation: Int? = nil,
		deliveryDate: Int? = nil,
		pdfModel: String? = nil,
		lastMainDoc: String? = nil,
		userAuthorId: String? = nil,
		paymentMethodId: String? = nil,
		paymentTermsId: String? = nil,
		availabilityId: String? = nil,
		shippingMethodId: String? = nil,
		sourceReasonId: String? = nil,
		externalContactIds: [String]? = nil,
		refExt: String? = nil,
		orderMethodId: String? = nil,
		billed: String? = nil,
		signedStatusCode: String? = nil,
		totalLocalTax1: String? = nil,
		totalLocalTax2: String? = nil,
		paymentMethodCode: String? = nil,
		paymentTermsCode: String? = nil,
		depositPercent: String? = nil,
		bankAccountId: String? = nil,
		availabilityCode: String? = nil,
		sourceReasonCode: String? = nil,
		warehouseId: String? = nil,
		deliveryAddressId: String? = nil,
		incotermsId: String? = nil,
		incotermsLocation: String? = nil,
		incotermsLabel: String? = nil,
		moduleSource: String? = nil,
		posSource: String? = nil,
		multicurrencyRate: String? = nil,
		multicurrencyTotalExclTax: String? = nil,
		multicurrencyTotalTax: String? = nil,
		multicurrencyTotalInclTax: String? = nil,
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
		self.clientRef = clientRef
		self.dateCreation = dateCreation
		self.dateOrder = dateOrder
		self.dateValidation = dateValidation
		self.deliveryDate = deliveryDate
		self.pdfModel = pdfModel
		self.lastMainDoc = lastMainDoc
		self.userAuthorId = userAuthorId
		self.paymentMethodId = paymentMethodId
		self.paymentTermsId = paymentTermsId
		self.availabilityId = availabilityId
		self.shippingMethodId = shippingMethodId
		self.sourceReasonId = sourceReasonId
		self.externalContactIds = externalContactIds
		self.refExt = refExt
		self.orderMethodId = orderMethodId
		self.billed = billed
		self.signedStatusCode = signedStatusCode
		self.totalLocalTax1 = totalLocalTax1
		self.totalLocalTax2 = totalLocalTax2
		self.paymentMethodCode = paymentMethodCode
		self.paymentTermsCode = paymentTermsCode
		self.depositPercent = depositPercent
		self.bankAccountId = bankAccountId
		self.availabilityCode = availabilityCode
		self.sourceReasonCode = sourceReasonCode
		self.warehouseId = warehouseId
		self.deliveryAddressId = deliveryAddressId
		self.incotermsId = incotermsId
		self.incotermsLocation = incotermsLocation
		self.incotermsLabel = incotermsLabel
		self.moduleSource = moduleSource
		self.posSource = posSource
		self.multicurrencyRate = multicurrencyRate
		self.multicurrencyTotalExclTax = multicurrencyTotalExclTax
		self.multicurrencyTotalTax = multicurrencyTotalTax
		self.multicurrencyTotalInclTax = multicurrencyTotalInclTax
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
			self.clientRef = try container.decodeIfPresent(String.self, forKey: .clientRef)
			self.dateCreation = try container.decodeIfPresent(MultiType.self, forKey: .dateCreation)?.intValue
			self.dateOrder = try container.decodeIfPresent(MultiType.self, forKey: .dateOrder)?.intValue
			self.dateValidation = try container.decodeIfPresent(MultiType.self, forKey: .dateValidation)?.intValue
			self.deliveryDate = try container.decodeIfPresent(MultiType.self, forKey: .deliveryDate)?.intValue
			self.pdfModel = try container.decodeIfPresent(String.self, forKey: .pdfModel)
			self.lastMainDoc = try container.decodeIfPresent(String.self, forKey: .lastMainDoc)
			self.userAuthorId = try container.decodeIfPresent(String.self, forKey: .userAuthorId)
			self.paymentMethodId = try container.decodeIfPresent(String.self, forKey: .paymentMethodId)
			self.paymentTermsId = try container.decodeIfPresent(String.self, forKey: .paymentTermsId)
			self.availabilityId = try container.decodeIfPresent(String.self, forKey: .availabilityId)
			self.shippingMethodId = try container.decodeIfPresent(String.self, forKey: .shippingMethodId)
			self.sourceReasonId = try container.decodeIfPresent(String.self, forKey: .sourceReasonId)
			self.lines = try container.decode([DolibarrOrderLine].self, forKey: .lines)
			self.externalContactIds = try container.decodeIfPresent([String].self, forKey: .externalContactIds)
			self.refExt = try container.decodeIfPresent(String.self, forKey: .refExt)
			self.orderMethodId = try container.decodeIdIfPresent(forKey: .orderMethodId)
			self.billed = try container.decodeIfPresent(MultiType.self, forKey: .billed)?.stringValue
			self.signedStatusCode = try container.decodeIfPresent(MultiType.self, forKey: .signedStatusCode)?.stringValue
			self.totalLocalTax1 = try container.decodeIfPresent(MultiType.self, forKey: .totalLocalTax1)?.stringValue
			self.totalLocalTax2 = try container.decodeIfPresent(MultiType.self, forKey: .totalLocalTax2)?.stringValue
			self.paymentMethodCode = try container.decodeIfPresent(String.self, forKey: .paymentMethodCode)
			self.paymentTermsCode = try container.decodeIfPresent(String.self, forKey: .paymentTermsCode)
			self.depositPercent = try container.decodeIfPresent(MultiType.self, forKey: .depositPercent)?.stringValue
			self.bankAccountId = try container.decodeIdIfPresent(forKey: .bankAccountId)
			self.availabilityCode = try container.decodeIfPresent(String.self, forKey: .availabilityCode)
			self.sourceReasonCode = try container.decodeIfPresent(String.self, forKey: .sourceReasonCode)
			self.warehouseId = try container.decodeIdIfPresent(forKey: .warehouseId)
			self.deliveryAddressId = try container.decodeIdIfPresent(forKey: .deliveryAddressId)
			self.incotermsId = try container.decodeIdIfPresent(forKey: .incotermsId)
			self.incotermsLocation = try container.decodeIfPresent(String.self, forKey: .incotermsLocation)
			self.incotermsLabel = try container.decodeIfPresent(String.self, forKey: .incotermsLabel)
			self.moduleSource = try container.decodeIfPresent(String.self, forKey: .moduleSource)
			self.posSource = try container.decodeIfPresent(MultiType.self, forKey: .posSource)?.stringValue
			self.multicurrencyRate = try container.decodeIfPresent(MultiType.self, forKey: .multicurrencyRate)?.stringValue
			self.multicurrencyTotalExclTax = try container.decodeIfPresent(MultiType.self, forKey: .multicurrencyTotalExclTax)?.stringValue
			self.multicurrencyTotalTax = try container.decodeIfPresent(MultiType.self, forKey: .multicurrencyTotalTax)?.stringValue
			self.multicurrencyTotalInclTax = try container.decodeIfPresent(MultiType.self, forKey: .multicurrencyTotalInclTax)?.stringValue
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

    public init(copying source: DolibarrOrder) {
        self.lines = source.lines
        self.clientRef = source.clientRef
        self.dateCreation = source.dateCreation
        self.dateOrder = source.dateOrder
        self.dateValidation = source.dateValidation
        self.deliveryDate = source.deliveryDate
        self.pdfModel = source.pdfModel
        self.lastMainDoc = source.lastMainDoc
        self.userAuthorId = source.userAuthorId
        self.paymentMethodId = source.paymentMethodId
        self.paymentTermsId = source.paymentTermsId
        self.availabilityId = source.availabilityId
        self.shippingMethodId = source.shippingMethodId
        self.sourceReasonId = source.sourceReasonId
        self.externalContactIds = source.externalContactIds
        self.refExt = source.refExt
        self.orderMethodId = source.orderMethodId
        self.billed = source.billed
        self.signedStatusCode = source.signedStatusCode
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.paymentMethodCode = source.paymentMethodCode
        self.paymentTermsCode = source.paymentTermsCode
        self.depositPercent = source.depositPercent
        self.bankAccountId = source.bankAccountId
        self.availabilityCode = source.availabilityCode
        self.sourceReasonCode = source.sourceReasonCode
        self.warehouseId = source.warehouseId
        self.deliveryAddressId = source.deliveryAddressId
        self.incotermsId = source.incotermsId
        self.incotermsLocation = source.incotermsLocation
        self.incotermsLabel = source.incotermsLabel
        self.moduleSource = source.moduleSource
        self.posSource = source.posSource
        self.multicurrencyRate = source.multicurrencyRate
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrOrder) {
        self.lines = source.lines
        self.clientRef = source.clientRef
        self.dateCreation = source.dateCreation
        self.dateOrder = source.dateOrder
        self.dateValidation = source.dateValidation
        self.deliveryDate = source.deliveryDate
        self.pdfModel = source.pdfModel
        self.lastMainDoc = source.lastMainDoc
        self.userAuthorId = source.userAuthorId
        self.paymentMethodId = source.paymentMethodId
        self.paymentTermsId = source.paymentTermsId
        self.availabilityId = source.availabilityId
        self.shippingMethodId = source.shippingMethodId
        self.sourceReasonId = source.sourceReasonId
        self.externalContactIds = source.externalContactIds
        self.refExt = source.refExt
        self.orderMethodId = source.orderMethodId
        self.billed = source.billed
        self.signedStatusCode = source.signedStatusCode
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.paymentMethodCode = source.paymentMethodCode
        self.paymentTermsCode = source.paymentTermsCode
        self.depositPercent = source.depositPercent
        self.bankAccountId = source.bankAccountId
        self.availabilityCode = source.availabilityCode
        self.sourceReasonCode = source.sourceReasonCode
        self.warehouseId = source.warehouseId
        self.deliveryAddressId = source.deliveryAddressId
        self.incotermsId = source.incotermsId
        self.incotermsLocation = source.incotermsLocation
        self.incotermsLabel = source.incotermsLabel
        self.moduleSource = source.moduleSource
        self.posSource = source.posSource
        self.multicurrencyRate = source.multicurrencyRate
        self.multicurrencyTotalExclTax = source.multicurrencyTotalExclTax
        self.multicurrencyTotalTax = source.multicurrencyTotalTax
        self.multicurrencyTotalInclTax = source.multicurrencyTotalInclTax
        super.copy(source)
    }

	// MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
		hasher.combine(lines)
		hasher.combine(optional: clientRef)
		hasher.combine(optional: dateCreation)
		hasher.combine(optional: dateOrder)
		hasher.combine(optional: dateValidation)
		hasher.combine(optional: deliveryDate)
		hasher.combine(optional: pdfModel)
		hasher.combine(optional: lastMainDoc)
		hasher.combine(optional: userAuthorId)
		hasher.combine(optional: paymentMethodId)
		hasher.combine(optional: paymentTermsId)
		hasher.combine(optional: availabilityId)
		hasher.combine(optional: shippingMethodId)
		hasher.combine(optional: sourceReasonId)
		hasher.combine(optional: externalContactIds)
		hasher.combine(optional: refExt)
		hasher.combine(optional: orderMethodId)
		hasher.combine(optional: billed)
		hasher.combine(optional: signedStatusCode)
		hasher.combine(optional: totalLocalTax1)
		hasher.combine(optional: totalLocalTax2)
		hasher.combine(optional: paymentMethodCode)
		hasher.combine(optional: paymentTermsCode)
		hasher.combine(optional: depositPercent)
		hasher.combine(optional: bankAccountId)
		hasher.combine(optional: availabilityCode)
		hasher.combine(optional: sourceReasonCode)
		hasher.combine(optional: warehouseId)
		hasher.combine(optional: deliveryAddressId)
		hasher.combine(optional: incotermsId)
		hasher.combine(optional: incotermsLocation)
		hasher.combine(optional: incotermsLabel)
		hasher.combine(optional: moduleSource)
		hasher.combine(optional: posSource)
		hasher.combine(optional: multicurrencyRate)
		hasher.combine(optional: multicurrencyTotalExclTax)
		hasher.combine(optional: multicurrencyTotalTax)
		hasher.combine(optional: multicurrencyTotalInclTax)
		super.hash(into: &hasher)
	}

	override public func isEqual(to other: CommonBusinessObject) -> Bool {
		guard let other = other as? DolibarrOrder else { return false }
		return lines == other.lines
		&& clientRef == other.clientRef
		&& dateCreation == other.dateCreation
		&& dateOrder == other.dateOrder
		&& dateValidation == other.dateValidation
		&& deliveryDate == other.deliveryDate
		&& pdfModel == other.pdfModel
		&& lastMainDoc == other.lastMainDoc
		&& userAuthorId == other.userAuthorId
		&& paymentMethodId == other.paymentMethodId
		&& paymentTermsId == other.paymentTermsId
		&& availabilityId == other.availabilityId
		&& shippingMethodId == other.shippingMethodId
		&& sourceReasonId == other.sourceReasonId
		&& externalContactIds == other.externalContactIds
		&& refExt == other.refExt
		&& orderMethodId == other.orderMethodId
		&& billed == other.billed
		&& signedStatusCode == other.signedStatusCode
		&& totalLocalTax1 == other.totalLocalTax1
		&& totalLocalTax2 == other.totalLocalTax2
		&& paymentMethodCode == other.paymentMethodCode
		&& paymentTermsCode == other.paymentTermsCode
		&& depositPercent == other.depositPercent
		&& bankAccountId == other.bankAccountId
		&& availabilityCode == other.availabilityCode
		&& sourceReasonCode == other.sourceReasonCode
		&& warehouseId == other.warehouseId
		&& deliveryAddressId == other.deliveryAddressId
		&& incotermsId == other.incotermsId
		&& incotermsLocation == other.incotermsLocation
		&& incotermsLabel == other.incotermsLabel
		&& moduleSource == other.moduleSource
		&& posSource == other.posSource
		&& multicurrencyRate == other.multicurrencyRate
		&& multicurrencyTotalExclTax == other.multicurrencyTotalExclTax
		&& multicurrencyTotalTax == other.multicurrencyTotalTax
		&& multicurrencyTotalInclTax == other.multicurrencyTotalInclTax
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(lines, forKey: .lines)
		try container.encodeIfPresent(clientRef, forKey: .clientRef)
		try container.encodeIfPresentAndNotZero(dateCreation, forKey: .dateCreation)
		try container.encodeIfPresentAndNotZero(dateOrder, forKey: .dateOrder)
		try container.encodeIfPresentAndNotZero(dateValidation, forKey: .dateValidation)
		try container.encodeIfPresentAndNotZero(deliveryDate, forKey: .deliveryDate)
		try container.encodeIfPresent(pdfModel, forKey: .pdfModel)
		try container.encodeIfPresent(lastMainDoc, forKey: .lastMainDoc)
		try container.encodeIfPresentAndNotEmpty(userAuthorId, forKey: .userAuthorId)
		try container.encodeIfPresentAndNotEmpty(paymentMethodId, forKey: .paymentMethodId)
		try container.encodeIfPresentAndNotEmpty(paymentTermsId, forKey: .paymentTermsId)
		try container.encodeIfPresentAndNotEmpty(availabilityId, forKey: .availabilityId)
		try container.encodeIfPresentAndNotEmpty(shippingMethodId, forKey: .shippingMethodId)
		try container.encodeIfPresentAndNotEmpty(sourceReasonId, forKey: .sourceReasonId)
		try container.encodeIfPresent(refExt, forKey: .refExt)
		try container.encodeIfPresentAndNotEmpty(orderMethodId, forKey: .orderMethodId)
		try container.encodeIfPresent(billed, forKey: .billed)
		try container.encodeIfPresent(signedStatusCode, forKey: .signedStatusCode)
		try container.encodeIfPresent(totalLocalTax1, forKey: .totalLocalTax1)
		try container.encodeIfPresent(totalLocalTax2, forKey: .totalLocalTax2)
		try container.encodeIfPresent(paymentMethodCode, forKey: .paymentMethodCode)
		try container.encodeIfPresent(paymentTermsCode, forKey: .paymentTermsCode)
		try container.encodeIfPresentAndNotEmpty(depositPercent, forKey: .depositPercent)
		try container.encodeIfPresentAndNotEmpty(bankAccountId, forKey: .bankAccountId)
		try container.encodeIfPresent(availabilityCode, forKey: .availabilityCode)
		try container.encodeIfPresent(sourceReasonCode, forKey: .sourceReasonCode)
		try container.encodeIfPresentAndNotEmpty(warehouseId, forKey: .warehouseId)
		try container.encodeIfPresentAndNotEmpty(deliveryAddressId, forKey: .deliveryAddressId)
		try container.encodeIfPresentAndNotEmpty(incotermsId, forKey: .incotermsId)
		try container.encodeIfPresent(incotermsLocation, forKey: .incotermsLocation)
		try container.encodeIfPresent(incotermsLabel, forKey: .incotermsLabel)
		try container.encodeIfPresent(moduleSource, forKey: .moduleSource)
		try container.encodeIfPresent(posSource, forKey: .posSource)
		try container.encodeIfPresent(multicurrencyRate, forKey: .multicurrencyRate)
		try container.encodeIfPresent(multicurrencyTotalExclTax, forKey: .multicurrencyTotalExclTax)
		try container.encodeIfPresent(multicurrencyTotalTax, forKey: .multicurrencyTotalTax)
		try container.encodeIfPresent(multicurrencyTotalInclTax, forKey: .multicurrencyTotalInclTax)
		try super.encode(to: encoder)
	}
}
