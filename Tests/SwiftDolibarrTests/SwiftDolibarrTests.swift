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

import Foundation
import Testing
@testable import SwiftDolibarr

@Test func example() async throws {
    // Write your test here and use APIs like `#expect(...)` to check expected conditions.
}

@Test func decodeSupplierOrder() async throws {
    let json = """
    {
        "id": "42",
        "ref": "CF2026-0001",
        "ref_supplier": "PO-9981",
        "socid": "7",
        "status": "3",
        "total_ht": "1000.00",
        "total_tva": "200.00",
        "total_ttc": "1200.00",
        "date_creation": 1700000000,
        "date_commande": 1700000100,
        "delivery_date": 1700100000,
        "billed": "0",
        "methode_commande_id": "2",
        "methode_commande": "Phone",
        "lines": [
            {
                "id": "1",
                "rang": "1",
                "fk_commande": "42",
                "ref_fourn": "SUP-REF-1",
                "desc": "Widget",
                "qty": "10",
                "subprice": "100.00",
                "tva_tx": "20.0",
                "total_ht": "1000.00",
                "total_tva": "200.00",
                "total_ttc": "1200.00",
                "special_code": "0",
                "remise_percent": "0.0"
            }
        ]
    }
    """
    let decoder = JSONDecoder()
    let order = try decoder.decode(DolibarrSupplierOrder.self, from: Data(json.utf8))

    #expect(order.id == "42")
    #expect(order.ref == "CF2026-0001")
    #expect(order.supplierRef == "PO-9981")
    #expect(order.thirdPartyId == "7")
    #expect(order.status == .supplierOrderSent)
    #expect(order.dateCreation == 1700000000)
    #expect(order.dateOrder == 1700000100)
    #expect(order.lines.count == 1)
    #expect(order.lines[0].supplierOrderId == "42")
    #expect(order.lines[0].supplierProductRef == "SUP-REF-1")
    #expect(order.orderMethodId == "2")
    #expect(order.orderMethod == "Phone")

    let encoder = JSONEncoder()
    let redecoded = try decoder.decode(DolibarrSupplierOrder.self, from: encoder.encode(order))
    #expect(keepingReadOnlyFields(of: order, in: redecoded) == order)
    #expect(redecoded.orderMethodId == "2")
    #expect(redecoded.orderMethod == "Phone")
}

@Test func decodeSupplierInvoice() async throws {
    let json = """
    {
        "id": "99",
        "ref": "FF2026-0001",
        "ref_supplier": "INV-4412",
        "socid": "7",
        "status": "2",
        "type": "0",
        "paye": "1",
        "close_code": "discount_vat",
        "total_ht": "500.00",
        "total_tva": "100.00",
        "total_ttc": "600.00",
        "date": 1700000000,
        "lines": [
            {
                "id": "1",
                "rang": "1",
                "fk_facture_fourn": "99",
                "ref_supplier": "SUP-REF-2",
                "desc": "Service",
                "qty": "1",
                "subprice": "500.00",
                "tva_tx": "20.0",
                "total_ht": "500.00",
                "total_tva": "100.00",
                "total_ttc": "600.00",
                "special_code": "0",
                "remise_percent": "0.0"
            }
        ]
    }
    """
    let decoder = JSONDecoder()
    let invoice = try decoder.decode(DolibarrSupplierInvoice.self, from: Data(json.utf8))

    #expect(invoice.id == "99")
    #expect(invoice.supplierRef == "INV-4412")
    #expect(invoice.status == .supplierInvoiceClosed)
    #expect(invoice.type == .standard)
    #expect(invoice.close == .discount)
    #expect(invoice.lines.count == 1)
    #expect(invoice.lines[0].supplierInvoiceId == "99")
    #expect(invoice.lines[0].supplierProductRef == "SUP-REF-2")

    let encoder = JSONEncoder()
    let redecoded = try decoder.decode(DolibarrSupplierInvoice.self, from: encoder.encode(invoice))
    #expect(keepingStatus(of: invoice, in: redecoded) == invoice)
}

/// Live `GET /supplierorders` response from Dolibarr v21 (approved order, not yet sent to supplier)
@Test func decodeLiveSupplierOrderV21() async throws {
    let json = """
    [
      {
        "id": "1",
        "entity": "1",
        "array_options": [],
        "contacts_ids": null,
        "linkedObjectsIds": null,
        "ref": "PO2506-0001",
        "statut": "2",
        "status": "2",
        "mode_reglement_id": null,
        "cond_reglement_id": null,
        "multicurrency_code": "EUR",
        "last_main_doc": "fournisseur/commande/PO2506-0001/PO2506-0001.pdf",
        "note_public": "",
        "note_private": "",
        "total_ht": "50.00000000",
        "total_tva": "10.00000000",
        "total_ttc": "60.00000000",
        "lines": [
          {
            "id": "1",
            "array_options": [],
            "ref": "P1",
            "total_ht": "50.00000000",
            "total_tva": "10.00000000",
            "total_ttc": "60.00000000",
            "product_type": "0",
            "fk_product": "1",
            "desc": "",
            "description": "",
            "product_ref": "P1",
            "product_label": "Produit 1",
            "qty": "1",
            "remise_percent": "0",
            "special_code": "0",
            "subprice": "50.00000000",
            "tva_tx": "20.0000",
            "fk_commande": "1",
            "rang": "1",
            "date_start": "",
            "date_end": "",
            "ref_supplier": "P1",
            "ref_fourn": "P1"
          }
        ],
        "date_creation": 1749822336,
        "date_validation": null,
        "user_validation_id": "1",
        "ref_supplier": "",
        "ref_fourn": null,
        "billed": "0",
        "socid": "2",
        "fourn_id": "2",
        "date": 1749822336,
        "date_valid": 1749823249,
        "date_approve": 1749823249,
        "date_approve2": "",
        "date_commande": "",
        "delivery_date": "",
        "user_author_id": "1",
        "user_approve_id": "1",
        "user_approve_id2": null
      }
    ]
    """
    let decoder = JSONDecoder()
    let orders = try decoder.decode([DolibarrSupplierOrder].self, from: Data(json.utf8))
    let order = try #require(orders.first)

    #expect(order.ref == "PO2506-0001")
    #expect(order.thirdPartyId == "2")
    #expect(order.status == .supplierOrderApproved)
    #expect(order.billed == "0")
    #expect(order.dateCreation == 1749822336)
    #expect(order.dateValidation == 1749823249)
    #expect(order.dateApproval == 1749823249)
    #expect(order.dateApproval2 == nil)
    #expect(order.dateOrder == nil)
    #expect(order.deliveryDate == nil)
    #expect(order.userAuthorId == "1")
    #expect(order.userApproveId == "1")
    #expect(order.userApproveId2 == nil)
    #expect(order.dateCreated == Date(timeIntervalSince1970: 1749822336))
    #expect(order.dateValidated == Date(timeIntervalSince1970: 1749823249))
    #expect(order.dateModified == nil)
    #expect(order.createdByUserId == "1")
    #expect(order.validatedByUserId == "1")
    #expect(order.lastMainDoc == "fournisseur/commande/PO2506-0001/PO2506-0001.pdf")
    #expect(order.lines.count == 1)
    #expect(order.lines[0].supplierOrderId == "1")
    #expect(order.lines[0].supplierProductRef == "P1")
    #expect(order.lines[0].productId == "1")
    #expect(order.isBilled == false)

    let encoder = JSONEncoder()
    let redecoded = try decoder.decode(DolibarrSupplierOrder.self, from: encoder.encode(order))
    #expect(keepingReadOnlyFields(of: order, in: redecoded) == order)
}

/// Live `GET /supplierinvoices` response from Dolibarr v21 (validated, unpaid invoice)
@Test func decodeLiveSupplierInvoiceV21() async throws {
    let json = """
    [
      {
        "id": "1",
        "entity": "1",
        "array_options": [],
        "contacts_ids": null,
        "linkedObjectsIds": null,
        "ref": "SI2610-0001",
        "ref_ext": "",
        "statut": "1",
        "status": "1",
        "mode_reglement_id": "2",
        "cond_reglement_id": "7",
        "multicurrency_code": "EUR",
        "last_main_doc": null,
        "note_public": "",
        "note_private": "",
        "total_ht": "50.00000000",
        "total_tva": "10.00000000",
        "total_ttc": "60.00000000",
        "lines": [
          {
            "id": "1",
            "array_options": [],
            "ref": "P1",
            "total_ht": "50.00000000",
            "total_tva": "10.00000000",
            "total_ttc": "60.00000000",
            "product_type": "0",
            "fk_product": "1",
            "desc": "Produit 1",
            "description": "Produit 1",
            "product_ref": "P1",
            "product_label": "Produit 1",
            "qty": "1",
            "remise_percent": "0",
            "special_code": "0",
            "subprice": "50.00000000",
            "tva_tx": "20.0000",
            "ref_supplier": "P1",
            "pu_ht": "50.00000000",
            "pu_ttc": "60.00000000",
            "fk_facture_fourn": "1",
            "date_start": "",
            "date_end": "",
            "rang": "1"
          }
        ],
        "date_creation": null,
        "date_validation": null,
        "tms": 1793176730,
        "user_creation_id": "1",
        "user_validation_id": "1",
        "type": 0,
        "subtype": 0,
        "socid": "2",
        "paye": "0",
        "date": 1793142000,
        "date_lim_reglement": null,
        "close_code": null,
        "close_note": null,
        "ref_supplier": "123456",
        "fk_statut": "1",
        "paid": "0",
        "datec": 1793176726,
        "date_echeance": 1793142000,
        "fk_user_valid": null
      }
    ]
    """
    let decoder = JSONDecoder()
    let invoices = try decoder.decode([DolibarrSupplierInvoice].self, from: Data(json.utf8))
    let invoice = try #require(invoices.first)

    #expect(invoice.ref == "SI2610-0001")
    #expect(invoice.supplierRef == "123456")
    #expect(invoice.thirdPartyId == "2")
    #expect(invoice.status == .validated)
    #expect(invoice.typeCode == "0")
    #expect(invoice.type == .standard)
    #expect(invoice.paidCode == "0")
    #expect(invoice.date == 1793142000)
    #expect(invoice.dateCreation == 1793176726)
    #expect(invoice.dateValidation == nil)
    #expect(invoice.dueDate == 1793142000)
    #expect(invoice.userAuthorId == "1")
    #expect(invoice.creationTimestamp == 1793176726)
    #expect(invoice.dateCreated == Date(timeIntervalSince1970: 1793176726))
    #expect(invoice.dateModified == Date(timeIntervalSince1970: 1793176730))
    #expect(invoice.dateValidated == nil)
    #expect(invoice.createdByUserId == "1")
    #expect(invoice.validatedByUserId == "1")
    #expect(invoice.paymentMethodId == "2")
    #expect(invoice.paymentTermsId == "7")
    #expect(invoice.lastMainDoc == nil)
    #expect(invoice.closeCode == nil)
    #expect(invoice.lines.count == 1)
    #expect(invoice.lines[0].supplierInvoiceId == "1")
    #expect(invoice.lines[0].supplierProductRef == "P1")
    #expect(invoice.lines[0].productId == "1")
    #expect(invoice.lines[0].productTypeCode == "0")
    #expect(invoice.lines[0].productType == .product)
    #expect(invoice.lines[0].dateStart == nil)
    #expect(invoice.lines[0].dateEnd == nil)

    let encoder = JSONEncoder()
    let redecoded = try decoder.decode(DolibarrSupplierInvoice.self, from: encoder.encode(invoice))
    #expect(keepingStatus(of: invoice, in: redecoded) == invoice)
}

// MARK: - Round trip

/// Objects with status routes don't encode their status, so a round trip can't bring it back
private func keepingStatus<T: CommonBusinessObject>(of original: T, in redecoded: T) -> T {
    redecoded.statusCode = original.statusCode
    return redecoded
}

/// Copies the line fields that are decoded but not encoded, to compare a round trip
private func restoreReadOnlyFields(from originals: [CommonCommercialTransactionObjectLine], to lines: [CommonCommercialTransactionObjectLine]) {
    for (original, line) in zip(originals, lines) {
        line.multicurrencyUnitPriceExclTax = original.multicurrencyUnitPriceExclTax
        line.localTax1Type = original.localTax1Type
        line.localTax2Type = original.localTax2Type
        line.totalLocalTax1 = original.totalLocalTax1
        line.totalLocalTax2 = original.totalLocalTax2
        line.multicurrencyTotalExclTax = original.multicurrencyTotalExclTax
        line.multicurrencyTotalTax = original.multicurrencyTotalTax
        line.multicurrencyTotalInclTax = original.multicurrencyTotalInclTax
        line.productDescription = original.productDescription
        line.productBarcode = original.productBarcode
        if let original = original as? CommonCustomerCommercialTransactionObjectLine,
           let line = line as? CommonCustomerCommercialTransactionObjectLine {
            line.marginRate = original.marginRate
            line.markRate = original.markRate
        }
    }
}

/// Copies the contract fields that are decoded but never encoded, to compare a round trip
private func keepingReadOnlyFields(of original: DolibarrContract, in redecoded: DolibarrContract) -> DolibarrContract {
    restoreReadOnlyFields(from: original.lines, to: redecoded.lines)
    return keepingStatus(of: original, in: redecoded)
}

/// Copies the order fields that are decoded but never encoded, to compare a round trip
private func keepingReadOnlyFields(of original: DolibarrOrder, in redecoded: DolibarrOrder) -> DolibarrOrder {
    restoreReadOnlyFields(from: original.lines, to: redecoded.lines)
    for (originalLine, line) in zip(original.lines, redecoded.lines) {
        line.productToBatch = originalLine.productToBatch
        line.weight = originalLine.weight
        line.weightUnits = originalLine.weightUnits
        line.volume = originalLine.volume
        line.volumeUnits = originalLine.volumeUnits
        line.packaging = originalLine.packaging
    }
    redecoded.billed = original.billed
    redecoded.signedStatusCode = original.signedStatusCode
    redecoded.totalLocalTax1 = original.totalLocalTax1
    redecoded.totalLocalTax2 = original.totalLocalTax2
    redecoded.paymentMethodCode = original.paymentMethodCode
    redecoded.paymentTermsCode = original.paymentTermsCode
    redecoded.availabilityCode = original.availabilityCode
    redecoded.sourceReasonCode = original.sourceReasonCode
    redecoded.incotermsLabel = original.incotermsLabel
    redecoded.multicurrencyTotalExclTax = original.multicurrencyTotalExclTax
    redecoded.multicurrencyTotalTax = original.multicurrencyTotalTax
    redecoded.multicurrencyTotalInclTax = original.multicurrencyTotalInclTax
    return keepingStatus(of: original, in: redecoded)
}

/// Copies the supplier order fields that are decoded but never encoded, to compare a round trip
private func keepingReadOnlyFields(of original: DolibarrSupplierOrder, in redecoded: DolibarrSupplierOrder) -> DolibarrSupplierOrder {
    restoreReadOnlyFields(from: original.lines, to: redecoded.lines)
    for (originalLine, line) in zip(original.lines, redecoded.lines) {
        line.supplierPriceId = originalLine.supplierPriceId
        line.parentLineId = originalLine.parentLineId
        line.productToBatch = originalLine.productToBatch
        line.stockableProduct = originalLine.stockableProduct
        line.packaging = originalLine.packaging
    }
    redecoded.billed = original.billed
    redecoded.paymentMethodCode = original.paymentMethodCode
    redecoded.paymentTermsCode = original.paymentTermsCode
    redecoded.totalLocalTax1 = original.totalLocalTax1
    redecoded.totalLocalTax2 = original.totalLocalTax2
    redecoded.incotermsLabel = original.incotermsLabel
    redecoded.multicurrencyTotalExclTax = original.multicurrencyTotalExclTax
    redecoded.multicurrencyTotalTax = original.multicurrencyTotalTax
    redecoded.multicurrencyTotalInclTax = original.multicurrencyTotalInclTax
    return keepingStatus(of: original, in: redecoded)
}

// MARK: - Equality and hashing

private func makeContact() -> DolibarrContact {
    DolibarrContact(
        email: "jane@example.com",
        lastname: "Doe",
        firstname: "Jane",
        address: "1 rue de la Paix",
        zipCode: "75002",
        city: "Paris",
        socid: "7",
        phoneMobile: "+33600000000",
        id: "12",
        statusCode: "1"
    )
}

@Test func contactCopyIsEqualWithSameHash() async throws {
    let contact = makeContact()
    let copy = DolibarrContact(copying: contact)

    #expect(copy == contact)
    #expect(copy.hashValue == contact.hashValue)
    #expect(AnyHashable(copy) == AnyHashable(contact))
}

@Test func contactsDifferingInAddressAreNotEqual() async throws {
    let contact = makeContact()
    let edited = DolibarrContact(copying: contact)
    edited.address = "2 avenue Foch"

    #expect(edited != contact)
    #expect(edited.hashValue != contact.hashValue)
    // Generic Equatable path, as used by SwiftUI diffing
    #expect(AnyHashable(edited) != AnyHashable(contact))
    #expect((edited as CommonBusinessObject) != (contact as CommonBusinessObject))
}

@Test func contactsDifferingInPhoneAreNotEqual() async throws {
    let contact = makeContact()
    let edited = DolibarrContact(copying: contact)
    edited.phoneMobile = "+33611111111"

    #expect(edited != contact)
    #expect(edited.hashValue != contact.hashValue)
    #expect(AnyHashable(edited) != AnyHashable(contact))
}

@Test func contactIsNotEqualToBaseObjectWithSameFields() async throws {
    let contact = makeContact()
    let base = CommonBusinessObject(id: contact.id, statusCode: contact.statusCode)

    #expect((contact as CommonBusinessObject) != base)
    #expect(base != (contact as CommonBusinessObject))
}

@Test func userDecodesNumericOrStringEntity() async throws {
    // Without multicompany, Dolibarr sets an admin user's entity to the integer 0
    for (entity, expected) in [("0", "0"), ("\"1\"", "1")] {
        let json = """
        { "id": "1", "statut": "1", "admin": "1", "login": "admin", "lastname": "SuperAdmin", "entity": \(entity) }
        """
        let user = try JSONDecoder().decode(DolibarrUser.self, from: Data(json.utf8))
        #expect(user.entityId == expected)
    }
}

@Test func thirdPartyDecodesLogoWithoutEncodingIt() async throws {
    let json = """
    { "id": "7", "name": "ACME", "status": "1", "logo": "acme.png" }
    """
    let thirdParty = try JSONDecoder().decode(DolibarrThirdParty.self, from: Data(json.utf8))
    #expect(thirdParty.logo == "acme.png")

    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(thirdParty)) as? [String: Any])
    #expect(body["logo"] == nil)
}

@Test func thirdPartyDecodesEmptyOrNullLogoAsNil() async throws {
    for logo in ["\"\"", "null"] {
        let json = """
        { "id": "7", "name": "ACME", "status": "1", "logo": \(logo) }
        """
        let thirdParty = try JSONDecoder().decode(DolibarrThirdParty.self, from: Data(json.utf8))
        #expect(thirdParty.logo == nil)
    }
}

@Test func thirdPartiesDifferingInLogoAreNotEqual() async throws {
    let thirdParty = DolibarrThirdParty(name: "ACME", logo: "acme.png", id: "7", statusCode: "1")
    let copy = DolibarrThirdParty(copying: thirdParty)
    #expect(copy.logo == "acme.png")
    #expect(copy == thirdParty)

    copy.logo = "acme-new.png"
    #expect(copy != thirdParty)
    #expect(copy.hashValue != thirdParty.hashValue)
}

@Test func thirdPartyDecodesAndEncodesBarcode() async throws {
    let json = """
    { "id": "7", "name": "ACME", "status": "1", "barcode": "3700000000001" }
    """
    let thirdParty = try JSONDecoder().decode(DolibarrThirdParty.self, from: Data(json.utf8))
    #expect(thirdParty.barcode == "3700000000001")

    // An empty barcode is sent, so an update clears it
    thirdParty.barcode = ""
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(thirdParty)) as? [String: Any])
    #expect(body["barcode"] as? String == "")
}

@Test func thirdPartiesDifferingInBarcodeAreNotEqual() async throws {
    let thirdParty = DolibarrThirdParty(name: "ACME", barcode: "3700000000001", id: "7", statusCode: "1")
    let copy = DolibarrThirdParty(copying: thirdParty)
    #expect(copy.barcode == "3700000000001")
    #expect(copy == thirdParty)

    copy.barcode = "3700000000002"
    #expect(copy != thirdParty)
    #expect(copy.hashValue != thirdParty.hashValue)
}

@Test func contactDecodesPhotoWithoutEncodingIt() async throws {
    let json = """
    { "id": "12", "lastname": "Doe", "status": "1", "photo": "jane.jpg" }
    """
    let contact = try JSONDecoder().decode(DolibarrContact.self, from: Data(json.utf8))
    #expect(contact.photo == "jane.jpg")

    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(contact)) as? [String: Any])
    #expect(body["photo"] == nil)
}

@Test func contactDecodesEmptyOrNullPhotoAsNil() async throws {
    for photo in ["\"\"", "null"] {
        let json = """
        { "id": "12", "lastname": "Doe", "status": "1", "photo": \(photo) }
        """
        let contact = try JSONDecoder().decode(DolibarrContact.self, from: Data(json.utf8))
        #expect(contact.photo == nil)
    }
}

@Test func contactsDifferingInPhotoAreNotEqual() async throws {
    let contact = makeContact()
    contact.photo = "jane.jpg"
    let copy = DolibarrContact(copying: contact)
    #expect(copy.photo == "jane.jpg")
    #expect(copy == contact)

    copy.photo = "jane-new.jpg"
    #expect(copy != contact)
    #expect(copy.hashValue != contact.hashValue)
}

/// Live user permissions `fournisseur` node from Dolibarr v21
@Test func decodeSupplierUserPermissions() async throws {
    let json = """
    {
        "user": {
            "user": {"lire": 1},
            "self": {"creer": 1},
            "user_advance": {"readperms": 1},
            "self_advance": {"readperms": 1},
            "group_advance": {"read": 1}
        },
        "fournisseur": {
            "lire": 1,
            "commande": {
                "lire": 1,
                "creer": 1,
                "approuver": 1,
                "commander": 1,
                "receptionner": 1,
                "supprimer": 1,
                "export": 1
            },
            "supplier_order_advance": {
                "validate": 1
            },
            "commande_advance": {
                "check": 1
            },
            "facture": {
                "lire": 1,
                "creer": 1,
                "supprimer": 1,
                "export": 1
            },
            "supplier_invoice_advance": {
                "validate": 1,
                "send": 1
            }
        }
    }
    """
    let decoder = JSONDecoder()
    let permissions = try decoder.decode(DolibarrUserPermissions.self, from: Data(json.utf8))
    let supplier = try #require(permissions.fournisseur)

    #expect(supplier.lire == 1)
    #expect(supplier.commande?.lire == 1)
    #expect(supplier.commande?.approuver == 1)
    #expect(supplier.commande?.approve2 == nil)
    #expect(supplier.commande?.commander == 1)
    #expect(supplier.commande?.receptionner == 1)
    #expect(supplier.commande?.export == 1)
    #expect(supplier.supplierOrderAdvance?["validate"] == 1)
    #expect(supplier.commandeAdvance?["check"] == 1)
    #expect(supplier.facture?.lire == 1)
    #expect(supplier.facture?.supprimer == 1)
    #expect(supplier.supplierInvoiceAdvance?["validate"] == 1)
    #expect(supplier.supplierInvoiceAdvance?["send"] == 1)

    let encoder = JSONEncoder()
    let redecoded = try decoder.decode(DolibarrUserPermissions.self, from: encoder.encode(permissions))
    #expect(redecoded == permissions)
}

/// `fournisseur.commande` node with `SUPPLIER_ORDER_3_STEPS_TO_BE_APPROVED` enabled
@Test func decodeSupplierOrderSecondLevelApprovalPermission() async throws {
    let json = """
    {
        "lire": 1,
        "creer": 1,
        "approuver": 1,
        "approve2": 1,
        "commander": 1,
        "receptionner": 1,
        "supprimer": 1,
        "export": 1
    }
    """
    let decoder = JSONDecoder()
    let permissions = try decoder.decode(DolibarrUserPermissionsSupplierOrder.self, from: Data(json.utf8))

    #expect(permissions.approuver == 1)
    #expect(permissions.approve2 == 1)

    let redecoded = try decoder.decode(DolibarrUserPermissionsSupplierOrder.self, from: JSONEncoder().encode(permissions))
    #expect(redecoded == permissions)
    #expect(redecoded.approve2 == 1)
}

/// Live `GET /supplierorders` response from Dolibarr v23 (draft order, and validated order with a line)
@Test func decodeLiveSupplierOrdersV23() async throws {
    let json = """
    [
      {
        "id": "1",
        "entity": "1",
        "array_options": [],
        "contacts_ids": null,
        "contacts_ids_internal": null,
        "linkedObjectsIds": null,
        "fk_project": null,
        "ref": "(PROV1)",
        "statut": "0",
        "status": "0",
        "mode_reglement_id": null,
        "cond_reglement_id": null,
        "multicurrency_code": "EUR",
        "model_pdf": "cornas",
        "last_main_doc": null,
        "note_public": "",
        "note_private": "",
        "total_ht": "0.00000000",
        "total_tva": "0.00000000",
        "total_ttc": "0.00000000",
        "lines": [],
        "civility_code": null,
        "date_creation": 1770736891,
        "date_validation": null,
        "user_creation_id": null,
        "user_validation_id": null,
        "totalpaid_multicurrency": null,
        "ref_supplier": "",
        "ref_fourn": null,
        "billed": "0",
        "socid": "22",
        "fourn_id": "22",
        "date": 1770736891,
        "date_valid": "",
        "date_approve": "",
        "date_approve2": "",
        "date_commande": "",
        "methode_commande_id": "0",
        "methode_commande": null,
        "delivery_date": "",
        "user_author_id": "1",
        "user_approve_id": null,
        "user_approve_id2": null
      },
      {
        "id": "2",
        "entity": "1",
        "array_options": [],
        "contacts_ids": null,
        "contacts_ids_internal": null,
        "linkedObjectsIds": null,
        "fk_project": "1",
        "ref": "PO2610-0001",
        "statut": "1",
        "status": "1",
        "mode_reglement_id": "2",
        "cond_reglement_id": "2",
        "multicurrency_code": "EUR",
        "model_pdf": "cornas",
        "last_main_doc": "fournisseur/commande/PO2610-0001/PO2610-0001.pdf",
        "note_public": "",
        "note_private": "",
        "total_ht": "100.00000000",
        "total_tva": "10.00000000",
        "total_ttc": "110.00000000",
        "lines": [
          {
            "id": "1",
            "array_options": {
              "options_soustotal_level": null,
              "options_soustotal_type": null,
              "options_soustotal_hidden": null,
              "options_soustotal_fk_free": null,
              "options_soustotal_always_shown": null,
              "options_soustotal_page_break": null
            },
            "contacts_ids_internal": null,
            "ref": "produit_1",
            "total_ht": "100.00000000",
            "total_tva": "10.00000000",
            "total_ttc": "110.00000000",
            "product_type": "0",
            "fk_product": "2",
            "desc": "<br>",
            "description": "<br>",
            "product_ref": "produit_1",
            "product_label": "produit 1",
            "product_custom_code": null,
            "qty": "10",
            "remise_percent": "0",
            "special_code": "0",
            "subprice": "10.00000000",
            "subprice_ttc": "11.00000000",
            "tva_tx": "10.0000",
            "fk_commande": "2",
            "rang": "1",
            "pu_ht": "10.00000000",
            "date_start": "",
            "date_end": "",
            "ref_supplier": "Aze",
            "ref_fourn": "Aze",
            "pu_ttc": "11.00000000"
          }
        ],
        "civility_code": null,
        "date_creation": 1793203889,
        "date_validation": null,
        "user_creation_id": null,
        "user_validation_id": "1",
        "totalpaid_multicurrency": null,
        "ref_supplier": "123456",
        "ref_fourn": null,
        "billed": "0",
        "socid": "2",
        "fourn_id": "2",
        "date": 1793203889,
        "date_valid": 1793203902,
        "date_approve": "",
        "date_approve2": "",
        "date_commande": "",
        "delivery_date": 1793142000,
        "cond_reglement_code": "30D",
        "mode_reglement_code": "VIR",
        "user_author_id": "1",
        "user_approve_id": null,
        "user_approve_id2": null
      }
    ]
    """
    let decoder = JSONDecoder()
    let orders = try decoder.decode([DolibarrSupplierOrder].self, from: Data(json.utf8))
    #expect(orders.count == 2)

    let draft = orders[0]
    #expect(draft.ref == "(PROV1)")
    #expect(draft.status == .draft)
    #expect(draft.thirdPartyId == "22")
    #expect(draft.pdfModel == "cornas")
    #expect(draft.dateCreation == 1770736891)
    #expect(draft.dateValidation == nil)
    #expect(draft.projectId == nil)
    #expect(draft.dateApproval == nil)
    #expect(draft.dateOrder == nil)
    #expect(draft.deliveryDate == nil)
    #expect(draft.userApproveId == nil)
    #expect(draft.lines.isEmpty)
    #expect(draft.orderMethodId == "0")
    #expect(draft.orderMethod == nil)

    let validated = orders[1]
    #expect(validated.ref == "PO2610-0001")
    #expect(validated.status == .validated)
    #expect(validated.supplierRef == "123456")
    #expect(validated.dateValidation == 1793203902)
    #expect(validated.deliveryDate == 1793142000)
    #expect(validated.paymentMethodId == "2")
    #expect(validated.paymentTermsId == "2")
    #expect(validated.paymentMethodCode == "VIR")
    #expect(validated.paymentTermsCode == "30D")
    #expect(validated.lastMainDoc == "fournisseur/commande/PO2610-0001/PO2610-0001.pdf")
    #expect(validated.projectId == "1")
    #expect(validated.lines.count == 1)

    let line = validated.lines[0]
    #expect(line.supplierOrderId == "2")
    #expect(line.supplierProductRef == "Aze")
    #expect(line.productId == "2")
    #expect(line.quantity == "10")
    #expect(line.arrayOptions?.count == 6)
    #expect(line.arrayOptions?["soustotal_level"] != nil)

    let encoder = JSONEncoder()
    let redecoded = try decoder.decode([DolibarrSupplierOrder].self, from: encoder.encode(orders))
    #expect(zip(orders, redecoded).map { keepingReadOnlyFields(of: $0, in: $1) } == orders)
}

/// Live `GET /supplierorders/{id}` response from Dolibarr v23 (ordered order, with ordering method)
@Test func decodeLiveSupplierOrderV23Ordered() async throws {
    let json = """
    {
      "id": "2",
      "entity": "1",
      "array_options": [],
      "linkedObjectsIds": null,
      "fk_project": "1",
      "ref": "PO2610-0001",
      "statut": "3",
      "status": "3",
      "mode_reglement_id": "2",
      "cond_reglement_id": "2",
      "multicurrency_code": "EUR",
      "model_pdf": "cornas",
      "last_main_doc": "fournisseur/commande/PO2610-0001/PO2610-0001.pdf",
      "note_public": "",
      "note_private": "Commentaire: test",
      "total_ht": "100.00000000",
      "total_tva": "10.00000000",
      "total_ttc": "110.00000000",
      "lines": [],
      "date_creation": 1793203889,
      "user_validation_id": "1",
      "ref_supplier": "123456",
      "billed": "1",
      "socid": "2",
      "fourn_id": "2",
      "date": 1793228400,
      "date_valid": 1793266243,
      "date_approve": 1793267823,
      "date_approve2": "",
      "date_commande": 1793228400,
      "methode_commande_id": "5",
      "methode_commande": "En ligne",
      "delivery_date": 1793142000,
      "user_author_id": "1",
      "user_approve_id": "1",
      "user_approve_id2": null
    }
    """
    let decoder = JSONDecoder()
    let order = try decoder.decode(DolibarrSupplierOrder.self, from: Data(json.utf8))

    #expect(order.status == .supplierOrderSent)
    #expect(order.dateOrder == 1793228400)
    #expect(order.dateApproval == 1793267823)
    #expect(order.userApproveId == "1")
    #expect(order.billed == "1")
    #expect(order.isBilled)
    #expect(order.orderMethodId == "5")
    #expect(order.orderMethod == "En ligne")
    #expect(order.projectId == "1")

    let copy = DolibarrSupplierOrder(copying: order)
    #expect(copy.orderMethodId == "5")
    #expect(copy.orderMethod == "En ligne")
    #expect(copy.projectId == "1")

    let encoder = JSONEncoder()
    let redecoded = try decoder.decode(DolibarrSupplierOrder.self, from: encoder.encode(order))
    #expect(redecoded.billed == nil)
    #expect(keepingReadOnlyFields(of: order, in: redecoded) == order)
    #expect(redecoded.orderMethodId == "5")
    #expect(redecoded.orderMethod == "En ligne")
    #expect(redecoded.projectId == "1")
}

/// `GET /supplierorders/{id}` fields set by `CommandeFournisseur::fetch` on Dolibarr develop
@Test func decodeSupplierOrderPaymentDeliveryAndMulticurrencyDetails() async throws {
    let json = """
    {
      "id": "7",
      "ref": "PO2612-0007",
      "socid": 4,
      "status": "2",
      "lines": [],
      "total_ht": "100.00000000",
      "total_tva": "20.00000000",
      "total_localtax1": "1.50000000",
      "total_localtax2": "0.00000000",
      "total_ttc": "121.50000000",
      "billed": 0,
      "user_author_id": 1,
      "user_approve_id": 3,
      "mode_reglement_id": 2,
      "mode_reglement_code": "VIR",
      "cond_reglement_id": "8",
      "cond_reglement_code": "PT_DELIVERY",
      "deposit_percent": 30,
      "fk_account": "1",
      "fk_warehouse": 5,
      "fk_incoterms": "3",
      "location_incoterms": "Le Havre",
      "label_incoterms": "FOB",
      "date_approve2": 1795089600,
      "multicurrency_code": "USD",
      "multicurrency_tx": "1.08000000",
      "multicurrency_total_ht": "108.00000000",
      "multicurrency_total_tva": "21.60000000",
      "multicurrency_total_ttc": "131.22000000"
    }
    """
    let decoder = JSONDecoder()
    let order = try decoder.decode(DolibarrSupplierOrder.self, from: Data(json.utf8))

    #expect(order.thirdPartyId == "4")
    #expect(order.billed == "0")
    #expect(order.isBilled == false)
    #expect(order.userAuthorId == "1")
    #expect(order.userApproveId == "3")
    #expect(order.paymentMethodId == "2")
    #expect(order.paymentMethodCode == "VIR")
    #expect(order.paymentTermsId == "8")
    #expect(order.paymentTermsCode == "PT_DELIVERY")
    #expect(order.depositPercent == "30")
    #expect(order.bankAccountId == "1")
    #expect(order.warehouseId == "5")
    #expect(order.incotermsId == "3")
    #expect(order.incotermsLocation == "Le Havre")
    #expect(order.incotermsLabel == "FOB")
    #expect(order.dateApproval2 == 1795089600)
    #expect(order.dateApproved2 == Date(timeIntervalSince1970: 1795089600))
    #expect(order.totalLocalTax1 == "1.50000000")
    #expect(order.totalLocalTax2 == "0.00000000")
    #expect(order.multicurrencyRate == "1.08000000")
    #expect(order.multicurrencyTotalExclTax == "108.00000000")
    #expect(order.multicurrencyTotalTax == "21.60000000")
    #expect(order.multicurrencyTotalInclTax == "131.22000000")
    #expect(order.depositPercentValue == 30)
    #expect(order.totalLocalTax1Value == 1.5)
    #expect(order.totalLocalTax2Value == 0)
    #expect(order.multicurrencyRateValue == 1.08)
    #expect(order.multicurrencyTotalExclTaxValue == 108)
    #expect(order.multicurrencyTotalTaxValue == 21.6)
    #expect(order.multicurrencyTotalInclTaxValue == 131.22)

    let data = try JSONEncoder().encode(order)
    let body = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
    #expect(body["deposit_percent"] as? String == "30")
    #expect(body["fk_account"] as? String == "1")
    #expect(body["fk_warehouse"] as? String == "5")
    #expect(body["fk_incoterms"] as? String == "3")
    #expect(body["location_incoterms"] as? String == "Le Havre")
    #expect(body["multicurrency_tx"] as? String == "1.08000000")

    // Read-only fields are never encoded
    for key in [
        "billed", "total_localtax1", "total_localtax2", "mode_reglement_code", "cond_reglement_code", "label_incoterms",
        "multicurrency_total_ht", "multicurrency_total_tva", "multicurrency_total_ttc"
    ] {
        #expect(body[key] == nil, "\(key) should not be encoded")
    }

    let redecoded = try decoder.decode(DolibarrSupplierOrder.self, from: data)
    #expect(keepingReadOnlyFields(of: order, in: redecoded) == order)
}

/// Dolibarr returns unset supplier order dates as `0`, `"0"`, `""` or `null`: they decode as `nil`, not as 1970
@Test func supplierOrderDecodesZeroOrEmptyDatesAsNil() async throws {
    let json = """
    {
      "id": "8",
      "ref": "(PROV8)",
      "socid": "4",
      "status": "0",
      "lines": [],
      "total_ht": "0",
      "total_tva": "0",
      "total_ttc": "0",
      "date_creation": 1795089600,
      "date_commande": 0,
      "date_valid": "0",
      "date_approve": null,
      "date_approve2": "",
      "delivery_date": "0",
      "fk_warehouse": "0",
      "fk_account": null,
      "fk_incoterms": "0",
      "location_incoterms": "",
      "deposit_percent": "",
      "multicurrency_tx": "",
      "multicurrency_total_ht": null
    }
    """
    let order = try JSONDecoder().decode(DolibarrSupplierOrder.self, from: Data(json.utf8))

    #expect(order.dateCreation == 1795089600)
    #expect(order.dateOrder == nil)
    #expect(order.dateOrdered == nil)
    #expect(order.dateValidation == nil)
    #expect(order.dateApproval == nil)
    #expect(order.dateApproved == nil)
    #expect(order.dateApproval2 == nil)
    #expect(order.dateApproved2 == nil)
    #expect(order.deliveryDate == nil)
    #expect(order.dateDelivery == nil)
    #expect(order.warehouseId == nil)
    #expect(order.bankAccountId == nil)
    #expect(order.incotermsId == nil)
    #expect(order.incotermsLocation == nil)
    #expect(order.depositPercent == nil)
    #expect(order.depositPercentValue == nil)
    #expect(order.multicurrencyRate == nil)
    #expect(order.multicurrencyTotalExclTax == nil)

    let redecoded = try JSONDecoder().decode(DolibarrSupplierOrder.self, from: JSONEncoder().encode(order))
    #expect(keepingStatus(of: order, in: redecoded) == order)
}

@Test func supplierOrderCopyKeepsPaymentDeliveryAndMulticurrencyDetails() async throws {
    let order = DolibarrSupplierOrder(
        billed: "1",
        warehouseId: "5",
        depositPercent: "30",
        bankAccountId: "1",
        paymentMethodCode: "VIR",
        totalLocalTax1: "1.5",
        incotermsId: "3",
        incotermsLocation: "Le Havre",
        incotermsLabel: "FOB",
        multicurrencyRate: "1.08",
        multicurrencyTotalInclTax: "131.22",
        thirdPartyId: "4",
        id: "7"
    )
    let copy = DolibarrSupplierOrder(copying: order)
    #expect(copy == order)
    #expect(copy.hashValue == order.hashValue)

    copy.warehouseId = "6"
    #expect(copy != order)

    let target = DolibarrSupplierOrder()
    target.copy(order)
    #expect(target == order)
}

/// `GET /setup/dictionary/ordering_methods` response (`rowid` as string or integer)
@Test func decodeOrderingMethods() async throws {
    let json = """
    [
        { "rowid": "1", "code": "OrderByMail", "label": "Courrier", "module": null },
        { "rowid": 5, "code": "OrderByWWW", "label": "En ligne", "module": null }
    ]
    """
    let decoder = JSONDecoder()
    let methods = try decoder.decode([DolibarrOrderingMethod].self, from: Data(json.utf8))

    #expect(methods.count == 2)
    #expect(methods[0] == DolibarrOrderingMethod(id: "1", code: "OrderByMail", label: "Courrier"))
    #expect(methods[1].id == "5")
    #expect(methods[1].code == "OrderByWWW")
    #expect(methods[1].label == "En ligne")
}

/// `GET /setup/dictionary/socialnetworks` response (`fetch_object` returns every column as a string)
@Test func decodeSocialNetworks() async throws {
    let json = """
    [
        { "rowid": "5", "entity": "1", "code": "facebook", "label": "Facebook", "url": "https://www.facebook.com/{socialid}", "icon": "fa-facebook", "active": "1" },
        { "rowid": 12, "entity": 1, "code": "mastodon", "label": "Mastodon", "url": "{socialid}", "icon": null, "active": 0 },
        { "rowid": "30", "code": "whatsapp", "label": "Whatsapp", "url": null }
    ]
    """
    let decoder = JSONDecoder()
    let networks = try decoder.decode([DolibarrSocialNetwork].self, from: Data(json.utf8))

    #expect(networks.count == 3)
    #expect(networks[0] == DolibarrSocialNetwork(id: "5", code: "facebook", label: "Facebook", url: "https://www.facebook.com/{socialid}", icon: "fa-facebook", active: true))
    #expect(networks[1].id == "12")
    #expect(networks[1].url == "{socialid}")
    #expect(networks[1].icon == nil)
    #expect(networks[1].active == false)
    #expect(networks[2].url == nil)
    #expect(networks[2].active == true)
}

/// Live `GET /orders` response from Dolibarr v24 (`subprice` and `subprice_ttc` returned as numbers)
@Test func decodeLiveOrdersV24() async throws {
    let json = """
    [
      {
        "id": "1",
        "entity": "1",
        "import_key": null,
        "array_options": {
          "options_test": null,
          "options_onepagebasket_hide_documents": null
        },
        "array_languages": null,
        "contacts_ids": null,
        "contacts_ids_internal": null,
        "linkedObjectsIds": {
          "facture": {
            "2": "1",
            "18": "6",
            "24": "11"
          },
          "shipping": {
            "12": "1"
          },
          "propal": {
            "1": "2"
          }
        },
        "canvas": null,
        "fk_project": null,
        "contact_id": null,
        "user": null,
        "product": null,
        "origin_type": null,
        "origin_id": null,
        "ref": "CO2504-0001",
        "ref_ext": null,
        "statut": "3",
        "status": "3",
        "country_id": null,
        "country_code": null,
        "state_id": null,
        "region_id": null,
        "mode_reglement_id": null,
        "cond_reglement_id": "2",
        "demand_reason_id": null,
        "transport_mode_id": null,
        "shipping_method_id": null,
        "shipping_method": null,
        "multicurrency_code": "EUR",
        "multicurrency_tx": "1.00000000",
        "multicurrency_total_ht": "80.00000000",
        "multicurrency_total_tva": "0.00000000",
        "multicurrency_total_localtax1": null,
        "multicurrency_total_localtax2": null,
        "multicurrency_total_ttc": "80.00000000",
        "model_pdf": "eratosthene",
        "last_main_doc": "commande/CO2504-0001/CO2504-0001.pdf",
        "fk_account": null,
        "note_public": "",
        "note_private": "",
        "total_ht": "80.00000000",
        "total_tva": "0.00000000",
        "total_localtax1": "0.00000000",
        "total_localtax2": "0.00000000",
        "total_ttc": "80.00000000",
        "lines": [
          {
            "id": "1",
            "entity": null,
            "import_key": null,
            "array_options": {
              "options_soustotal_level": null,
              "options_soustotal_type": null,
              "options_soustotal_hidden": null,
              "options_soustotal_fk_free": null,
              "options_soustotal_always_shown": null,
              "options_soustotal_page_break": null
            },
            "array_languages": null,
            "contacts_ids": null,
            "contacts_ids_internal": null,
            "linkedObjectsIds": null,
            "canvas": null,
            "origin_type": null,
            "origin_id": null,
            "ref": "produit2",
            "ref_ext": "",
            "statut": null,
            "status": null,
            "multicurrency_tx": null,
            "multicurrency_total_ht": "80.00000000",
            "multicurrency_total_tva": "0.00000000",
            "multicurrency_total_ttc": "80.00000000",
            "last_main_doc": null,
            "total_ht": "80.00000000",
            "total_tva": "0.00000000",
            "total_localtax1": "0.00000000",
            "total_localtax2": "0.00000000",
            "total_ttc": "80.00000000",
            "lines": null,
            "specimen": 0,
            "extraparams": [],
            "rowid": "1",
            "weight_units": "0",
            "volume_units": "0",
            "product_type": "0",
            "fk_product": "3",
            "desc": "produit 1",
            "description": "produit 1",
            "product_ref": "produit2",
            "product_label": "produit 2",
            "product_desc": "produit 1",
            "product_custom_code": "",
            "fk_product_type": "0",
            "qty": "4",
            "remise_percent": "0",
            "info_bits": "0",
            "special_code": "0",
            "subprice": 20,
            "subprice_ttc": 0,
            "tva_tx": "0.0000",
            "multicurrency_subprice": "20.00000000",
            "multicurrency_subprice_ttc": "0.00000000",
            "libelle": "produit 2",
            "price": "20",
            "localtax1_tx": "0.0000",
            "localtax2_tx": "0.0000",
            "fk_commande": "1",
            "commande_id": "1",
            "rang": "1",
            "pa_ht": "0.00000000",
            "marge_tx": "",
            "marque_tx": 100,
            "date_start": "",
            "date_end": ""
          }
        ],
        "date_creation": 1743773588,
        "date_validation": 1743773595,
        "date_modification": 1773132910,
        "user_creation_id": "3",
        "user_validation_id": "3",
        "user_modification_id": "5",
        "specimen": 0,
        "extraparams": [],
        "socid": "2",
        "ref_client": null,
        "billed": "0",
        "cond_reglement_code": "30D",
        "date": 1743717600,
        "date_commande": 1743717600,
        "delivery_date": "",
        "source": "0",
        "signed_status": 0,
        "user_author_id": "3"
      }
    ]
    """
    let decoder = JSONDecoder()
    let orders = try decoder.decode([DolibarrOrder].self, from: Data(json.utf8))
    let order = try #require(orders.first)

    #expect(order.ref == "CO2504-0001")
    #expect(order.thirdPartyId == "2")
    #expect(order.totalExclTax == "80.00000000")
    #expect(order.dateCreated == Date(timeIntervalSince1970: 1743773588))
    #expect(order.dateValidated == Date(timeIntervalSince1970: 1743773595))
    #expect(order.dateModified == Date(timeIntervalSince1970: 1773132910))
    #expect(order.createdByUserId == "3")
    #expect(order.validatedByUserId == "3")
    #expect(order.modifiedByUserId == "5")
    #expect(order.projectId == nil)
    #expect(order.refExt == nil)
    #expect(order.orderMethodId == nil)
    #expect(order.billed == "0")
    #expect(order.signedStatusCode == "0")
    #expect(order.totalLocalTax1 == "0.00000000")
    #expect(order.paymentTermsCode == "30D")
    #expect(order.bankAccountId == nil)
    #expect(order.multicurrencyRate == "1.00000000")
    #expect(order.multicurrencyTotalExclTax == "80.00000000")
    #expect(order.multicurrencyTotalTax == "0.00000000")
    #expect(order.multicurrencyTotalInclTax == "80.00000000")
    #expect(order.lines.count == 1)

    let line = order.lines[0]
    #expect(line.orderId == "1")
    #expect(line.quantity == "4")
    #expect(line.unitPriceExclTax == "20")
    #expect(line.unitPriceInclTax == "0")

    let encoder = JSONEncoder()
    let redecoded = try decoder.decode([DolibarrOrder].self, from: encoder.encode(orders))
    #expect(redecoded[0].multicurrencyRate == "1.00000000")
    #expect(redecoded[0].multicurrencyTotalExclTax == nil)
    #expect(zip(orders, redecoded).map { keepingReadOnlyFields(of: $0, in: $1) } == orders)
}

@Test func warehousesDifferingInLabelAreNotEqual() async throws {
    let warehouse = DolibarrWarehouse(label: "Main", city: "Lyon", id: "3", statusCode: "1")
    let copy = DolibarrWarehouse(copying: warehouse)

    #expect(copy == warehouse)
    #expect(copy.hashValue == warehouse.hashValue)

    copy.label = "Annex"

    #expect(copy != warehouse)
    #expect(AnyHashable(copy) != AnyHashable(warehouse))
    #expect((copy as CommonBusinessObject) != (warehouse as CommonBusinessObject))
}

private func makeInvoice() -> DolibarrInvoice {
    DolibarrInvoice(
        date: 1700000000,
        lines: [DolibarrInvoiceLine(invoiceId: "5", quantity: "2", id: "51", rang: "1")],
        thirdPartyId: "7",
        statusCode: "1",
        ref: "FA2026-0001",
        totalExclTax: "100.00",
        id: "5"
    )
}

@Test func invoiceCopyIsEqualWithSameHash() async throws {
    let invoice = makeInvoice()
    let copy = DolibarrInvoice(copying: invoice)

    #expect(copy == invoice)
    #expect(copy.hashValue == invoice.hashValue)
    #expect(AnyHashable(copy) == AnyHashable(invoice))
}

@Test func invoicesDifferingInSubclassOrCommercialFieldsAreNotEqual() async throws {
    let invoice = makeInvoice()

    let paid = DolibarrInvoice(copying: invoice)
    paid.paidCode = "1"
    #expect(paid != invoice)
    #expect(AnyHashable(paid) != AnyHashable(invoice))
    #expect((paid as CommonBusinessObject) != (invoice as CommonBusinessObject))

    let renamed = DolibarrInvoice(copying: invoice)
    renamed.ref = "FA2026-0002"
    #expect(renamed != invoice)
    #expect((renamed as CommonBusinessObject) != (invoice as CommonBusinessObject))
}

@Test func linesDifferingInSubclassOrCommercialFieldsAreNotEqual() async throws {
    let line = DolibarrInvoiceLine(invoiceId: "5", quantity: "2", id: "51", rang: "1")
    let copy = DolibarrInvoiceLine(copying: line)

    #expect(copy == line)
    #expect(copy.hashValue == line.hashValue)

    let moved = DolibarrInvoiceLine(copying: line)
    moved.invoiceId = "6"
    #expect(moved != line)
    #expect(AnyHashable(moved) != AnyHashable(line))
    #expect((moved as CommonBusinessObjectLine) != (line as CommonBusinessObjectLine))

    let requantified = DolibarrInvoiceLine(copying: line)
    requantified.quantity = "3"
    #expect(requantified != line)

    let orderLine = DolibarrOrderLine(orderId: "8", quantity: "2", id: "81", rang: "1")
    let editedOrderLine = DolibarrOrderLine(copying: orderLine)
    editedOrderLine.orderId = "9"
    #expect(editedOrderLine != orderLine)
}

@Test func lineIsNotEqualToLineOfAnotherTypeWithSameFields() async throws {
    let invoiceLine = DolibarrInvoiceLine(id: "1", rang: "1")
    let orderLine = DolibarrOrderLine(id: "1", rang: "1")

    #expect((invoiceLine as CommonBusinessObjectLine) != (orderLine as CommonBusinessObjectLine))
}

@Test func categoriesWithSameIdButDifferentLabelAreNotEqual() async throws {
    let category = DolibarrCategory(id: "4", label: "Clients")
    let renamed = DolibarrCategory(id: "4", label: "Prospects")

    #expect(renamed != category)
    #expect(DolibarrCategory(id: "4", label: "Clients") == category)
}

/// `GET /categories` returns `type` and `fk_parent` as numbers or numeric strings, and `description` or `color` may be null
@Test func decodeCategories() async throws {
    let json = """
    [
        {
            "id": "4",
            "fk_parent": 0,
            "label": "Clothing",
            "description": "All clothes",
            "type": 0,
            "color": "ff0000"
        },
        {
            "id": "5",
            "fk_parent": "4",
            "label": "Women",
            "description": null,
            "type": "0",
            "color": null
        },
        {
            "id": "6",
            "fk_parent": 0,
            "label": "VIP"
        }
    ]
    """
    let categories = try JSONDecoder().decode([DolibarrCategory].self, from: Data(json.utf8))

    #expect(categories.count == 3)
    #expect(categories[0].parentId == 0)
    #expect(categories[0].type == 0)
    #expect(categories[0].color == "ff0000")
    #expect(categories[0].description == "All clothes")
    #expect(categories[1].parentId == 4)
    #expect(categories[1].type == 0)
    #expect(categories[1].description.isEmpty)
    #expect(categories[1].color.isEmpty)
    #expect(categories[2].type == nil)
}

@Test func encodeCategoryWithoutTypeAndWithClearableFields() async throws {
    let category = DolibarrCategory(id: "5", parentId: 4, label: "Women", description: "", type: 2, color: "")
    let data = try JSONEncoder().encode(category)
    let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])

    // Dolibarr ignores type changes on update, so it is never sent
    #expect(body["type"] == nil)
    #expect(body["fk_parent"] as? Int == 4)
    #expect(body["label"] as? String == "Women")
    // Empty values are sent so they can be cleared
    #expect(body["description"] as? String == "")
    #expect(body["color"] as? String == "")
}

@Test func copiedCategoryIsEqualUntilEdited() async throws {
    let category = DolibarrCategory(id: "5", parentId: 4, label: "Women", description: "Clothes", type: 0, color: "00ff00")
    let edited = DolibarrCategory(copying: category)

    #expect(edited == category)
    edited.color = "0000ff"
    #expect(edited != category)
    category.copy(edited)
    #expect(category.color == "0000ff")
    #expect(category.type == 0)
}

@Test func objectStatusesDifferingInDomainAreNotEqual() async throws {
    var status = DolibarrObjectStatus.draft
    status.domain = .warehouse

    #expect(status != .draft)
    #expect(Set([status, .draft]).count == 2)
}

/// Live user permissions `categorie` node from Dolibarr v21
@Test func decodeCategoryUserPermissions() async throws {
    let json = """
    {
        "user": {
            "user": {"lire": 1},
            "self": {"creer": 1},
            "user_advance": {"readperms": 1},
            "self_advance": {"readperms": 1},
            "group_advance": {"read": 1}
        },
        "categorie": {
            "lire": 1,
            "creer": 1,
            "supprimer": 1
        }
    }
    """
    let decoder = JSONDecoder()
    let permissions = try decoder.decode(DolibarrUserPermissions.self, from: Data(json.utf8))
    let category = try #require(permissions.categorie)

    #expect(category.lire == 1)
    #expect(category.creer == 1)
    #expect(category.supprimer == 1)

    let encoder = JSONEncoder()
    let redecoded = try decoder.decode(DolibarrUserPermissions.self, from: encoder.encode(permissions))
    #expect(redecoded == permissions)
}

/// Live `GET /documents` response from Dolibarr v21 (supplier order, `db` object and server path removed)
@Test func decodeLiveDocumentsV21() async throws {
    let json = """
    [
      {
        "name": null,
        "path": "/var/www/documents/fournisseur/commande/PO2506-0001",
        "level1name": "PO2506-0001",
        "relativename": "PO2506-0001.pdf",
        "fullname": "/var/www/documents/fournisseur/commande/PO2506-0001/PO2506-0001.pdf",
        "date": 1749823249,
        "size": 8248,
        "type": "file",
        "module": null,
        "id": "4",
        "entity": "1",
        "error": null,
        "errors": [],
        "\\u0000CommonObject\\u0000validateFieldsErrors": [],
        "element": null,
        "array_options": [],
        "\\u0000CommonObject\\u0000linkedObjectsFullLoaded": [],
        "ref": "4",
        "description": "",
        "label": "d89621cbceecf537199642ec40f6ebd2",
        "filename": "PO2506-0001.pdf",
        "filepath": "fournisseur/commande/PO2506-0001",
        "fullpath_orig": "",
        "keywords": "",
        "content": null,
        "cover": null,
        "position": "1",
        "gen_or_uploaded": "generated",
        "date_c": 1749822350,
        "date_m": 1749823249,
        "fk_user_c": "1",
        "fk_user_m": "1",
        "acl": null,
        "src_object_type": "commande_fournisseur",
        "src_object_id": "1",
        "share": null
      }
    ]
    """
    let decoder = JSONDecoder()
    let documents = try decoder.decode([DolibarrDocument].self, from: Data(json.utf8))
    #expect(documents.count == 1)

    let document = documents[0]
    #expect(document.id == "4")
    #expect(document.name == nil)
    #expect(document.path == "/var/www/documents/fournisseur/commande/PO2506-0001")
    #expect(document.level1name == "PO2506-0001")
    #expect(document.relativename == "PO2506-0001.pdf")
    #expect(document.fullname == "/var/www/documents/fournisseur/commande/PO2506-0001/PO2506-0001.pdf")
    #expect(document.date == 1749823249)
    #expect(document.size == 8248)
    #expect(document.type == "file")
    #expect(document.filename == "PO2506-0001.pdf")
    #expect(document.filepath == "fournisseur/commande/PO2506-0001")
    #expect(document.genOrUploaded == "generated")
    #expect(document.srcObjectType == "commande_fournisseur")
    #expect(document.srcObjectId == "1")
    #expect(document.share == nil)
    #expect(document.position == 1)
    #expect(document.cover == nil)
    #expect(document.contentType == nil)
}

/// `GET /documents` response shape from Dolibarr v23 (dol_dir_list row merged with the ECM line)
@Test func decodeLiveDocumentsV23() async throws {
    let json = """
    [
      {
        "name": null,
        "path": "/var/www/documents/fournisseur/commande/PO2506-0001",
        "level1name": "PO2506-0001",
        "relativename": "PO2506-0001.pdf",
        "fullname": "/var/www/documents/fournisseur/commande/PO2506-0001/PO2506-0001.pdf",
        "date": 1749823249,
        "size": 8248,
        "type": "file",
        "id": "4",
        "ref": "4",
        "label": "d89621cbceecf537199642ec40f6ebd2",
        "filename": "PO2506-0001.pdf",
        "filepath": "fournisseur/commande/PO2506-0001",
        "position": "1",
        "gen_or_uploaded": "generated",
        "date_c": 1749822350,
        "src_object_type": "commande_fournisseur",
        "src_object_id": "1",
        "share": null,
        "content-type": "application/pdf"
      }
    ]
    """
    let decoder = JSONDecoder()
    let document = try #require(try decoder.decode([DolibarrDocument].self, from: Data(json.utf8)).first)

    #expect(document.id == "4")
    #expect(document.filename == "PO2506-0001.pdf")
    #expect(document.filepath == "fournisseur/commande/PO2506-0001")
    #expect(document.genOrUploaded == "generated")
    #expect(document.srcObjectType == "commande_fournisseur")
    #expect(document.srcObjectId == "1")
    #expect(document.position == 1)
    #expect(document.contentType == "application/pdf")
}

/// Live `GET /documents` response from Dolibarr v24 (supplier order, no `id`, `path`, `fullname` or `src_object_*`)
@Test func decodeLiveDocumentsV24() async throws {
    let json = """
    [
      {
        "name": "PO2610-0005.pdf",
        "level1name": "PO2610-0005",
        "relativename": "PO2610-0005.pdf",
        "date": 1793380987,
        "size": 19673,
        "type": "file",
        "ref": "136",
        "label": "299f507314c0e063aa90056eee746a08",
        "filepath": "fournisseur/commande/PO2610-0005",
        "filename": "PO2610-0005.pdf",
        "fullpath_orig": "",
        "position": "1",
        "gen_or_uploaded": "generated",
        "description": null,
        "keywords": "",
        "cover": null,
        "share": null,
        "date_c": 1793380987,
        "agenda_id": null,
        "fk_user_c": "1",
        "fk_user_m": null,
        "note_private": null,
        "note_public": null,
        "content-type": "application/pdf"
      }
    ]
    """
    let decoder = JSONDecoder()
    let documents = try decoder.decode([DolibarrDocument].self, from: Data(json.utf8))
    #expect(documents.count == 1)

    let document = documents[0]
    #expect(document.id == "136")
    #expect(document.name == "PO2610-0005.pdf")
    #expect(document.path == "")
    #expect(document.level1name == "PO2610-0005")
    #expect(document.relativename == "PO2610-0005.pdf")
    #expect(document.fullname == "")
    #expect(document.date == 1793380987)
    #expect(document.size == 19673)
    #expect(document.type == "file")
    #expect(document.filename == "PO2610-0005.pdf")
    #expect(document.filepath == "fournisseur/commande/PO2610-0005")
    #expect(document.genOrUploaded == "generated")
    #expect(document.srcObjectType == "")
    #expect(document.srcObjectId == "")
    #expect(document.share == nil)
    #expect(document.position == 1)
    #expect(document.cover == nil)
    #expect(document.contentType == "application/pdf")
}

/// `GET /documents` response shape from Dolibarr develop (v24 shape plus `date_creation`)
@Test func decodeDocumentsDevelop() async throws {
    let json = """
    [
      {
        "name": "PO2610-0005.pdf",
        "level1name": "PO2610-0005",
        "relativename": "PO2610-0005.pdf",
        "date": 1793380987,
        "size": 19673,
        "type": "file",
        "ref": "136",
        "filepath": "fournisseur/commande/PO2610-0005",
        "filename": "PO2610-0005.pdf",
        "gen_or_uploaded": "generated",
        "share": null,
        "date_c": 1793380987,
        "date_creation": 1793380987,
        "content-type": "application/pdf"
      }
    ]
    """
    let decoder = JSONDecoder()
    let document = try #require(try decoder.decode([DolibarrDocument].self, from: Data(json.utf8)).first)

    #expect(document.id == "136")
    #expect(document.filename == "PO2610-0005.pdf")
    #expect(document.position == nil)
    #expect(document.contentType == "application/pdf")
}

/// `GET /documents` item for a product photo, with a numeric position and the cover flag set
@Test func decodeDocumentWithNumericPositionAndCover() async throws {
    let json = """
    {
        "name": "photo.jpg",
        "level1name": "PROD-001",
        "relativename": "photo.jpg",
        "date": 1793380987,
        "size": 1024,
        "type": "file",
        "ref": "12",
        "filename": "photo.jpg",
        "filepath": "produit/PROD-001",
        "position": 2,
        "cover": "1",
        "content-type": "image/jpeg"
    }
    """
    let document = try JSONDecoder().decode(DolibarrDocument.self, from: Data(json.utf8))

    #expect(document.position == 2)
    #expect(document.cover == "1")
    #expect(document.contentType == "image/jpeg")
}

/// `GET /documents` item for a file without an ECM entry (dol_dir_list fields only)
@Test func decodeDocumentWithoutEcmRow() async throws {
    let json = """
    {
        "name": "photo.jpg",
        "level1name": "PO2610-0005",
        "relativename": "photo.jpg",
        "date": 1793380987,
        "size": 1024,
        "type": "file"
    }
    """
    let decoder = JSONDecoder()
    let document = try decoder.decode(DolibarrDocument.self, from: Data(json.utf8))

    #expect(document.id == "PO2610-0005/photo.jpg")
    #expect(document.filename == "photo.jpg")
    #expect(document.filepath == "")
    #expect(document.genOrUploaded == "")
    #expect(document.path == "")
    #expect(document.fullname == "")
    #expect(document.srcObjectType == "")
    #expect(document.position == nil)
    #expect(document.cover == nil)
    #expect(document.contentType == nil)
}

/// `GET /documents` item from Dolibarr v24 with the ECM rowid `ref` returned as a number
@Test func decodeDocumentWithNumericRef() async throws {
    let json = """
    {
        "name": "PO2610-0005.pdf",
        "level1name": "PO2610-0005",
        "relativename": "PO2610-0005.pdf",
        "date": 1793380987,
        "size": 19673,
        "type": "file",
        "ref": 136,
        "filepath": "fournisseur/commande/PO2610-0005",
        "filename": "PO2610-0005.pdf"
    }
    """
    let decoder = JSONDecoder()
    let document = try decoder.decode(DolibarrDocument.self, from: Data(json.utf8))

    #expect(document.id == "136")
}

/// `GET /documents` response from Dolibarr v24 mixing a file with and a file without an ECM entry
@Test func decodeMixedDocumentList() async throws {
    let json = """
    [
      {
        "name": "PO2610-0005.pdf",
        "level1name": "PO2610-0005",
        "relativename": "PO2610-0005.pdf",
        "date": 1793380987,
        "size": 19673,
        "type": "file",
        "ref": "136",
        "filepath": "fournisseur/commande/PO2610-0005",
        "filename": "PO2610-0005.pdf",
        "gen_or_uploaded": "generated"
      },
      {
        "name": "photo.jpg",
        "level1name": "PO2610-0005",
        "relativename": "photo.jpg",
        "date": 1793380990,
        "size": 1024,
        "type": "file"
      }
    ]
    """
    let decoder = JSONDecoder()
    let documents = try decoder.decode([DolibarrDocument].self, from: Data(json.utf8))

    #expect(documents.count == 2)
    #expect(documents[0].id == "136")
    #expect(documents[1].id == "PO2610-0005/photo.jpg")
    #expect(documents[0] != documents[1])
}

@Test func decodeDocumentMissingRequiredKeyFails() async throws {
    let json = """
    {
        "name": "photo.jpg",
        "level1name": "PO2610-0005",
        "relativename": "photo.jpg",
        "date": 1793380987,
        "type": "file"
    }
    """
    let decoder = JSONDecoder()
    #expect(throws: DecodingError.self) {
        try decoder.decode(DolibarrDocument.self, from: Data(json.utf8))
    }
}

@Test func documentsWithSameFilenameInDifferentObjectsAreNotEqual() async throws {
    let first = """
    {"name": "photo.jpg", "level1name": "PO2610-0005", "relativename": "photo.jpg", "date": 1793380987, "size": 1024, "type": "file"}
    """
    let second = """
    {"name": "photo.jpg", "level1name": "PO2610-0006", "relativename": "photo.jpg", "date": 1793380987, "size": 1024, "type": "file"}
    """
    let decoder = JSONDecoder()
    let firstDocument = try decoder.decode(DolibarrDocument.self, from: Data(first.utf8))
    let secondDocument = try decoder.decode(DolibarrDocument.self, from: Data(second.utf8))

    #expect(firstDocument != secondDocument)
}

/// `fk_project` returned as a string or number, with `null`, missing, empty and zero values meaning no project
@Test(arguments: [
    (#""fk_project": "12","#, "12" as String?),
    (#""fk_project": 12,"#, "12"),
    (#""fk_project": null,"#, nil),
    ("", nil),
    (#""fk_project": "","#, nil),
    (#""fk_project": "0","#, nil),
    (#""fk_project": 0,"#, nil)
])
func decodeProjectId(field: String, expected: String?) async throws {
    let json = """
    { \(field) "id": "3", "label": "Main" }
    """
    let warehouse = try JSONDecoder().decode(DolibarrWarehouse.self, from: Data(json.utf8))

    #expect(warehouse.projectId == expected)
}

@Test func commercialTransactionsPassProjectIdToSuperclass() async throws {
    #expect(DolibarrQuote(projectId: "7").projectId == "7")
    #expect(DolibarrOrder(projectId: "7").projectId == "7")
    #expect(DolibarrInvoice(projectId: "7").projectId == "7")
    #expect(DolibarrSupplierOrder(projectId: "7").projectId == "7")
    #expect(DolibarrSupplierInvoice(projectId: "7").projectId == "7")
}

@Test func commercialTransactionProjectIdRoundTrip() async throws {
    let order = DolibarrSupplierOrder(thirdPartyId: "2", ref: "PO2610-0001", projectId: "7", id: "1")
    let data = try JSONEncoder().encode(order)
    let encoded = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])

    #expect(encoded["fk_project"] as? String == "7")
    #expect(keepingStatus(of: order, in: try JSONDecoder().decode(DolibarrSupplierOrder.self, from: data)) == order)
    #expect(DolibarrSupplierOrder(copying: order).projectId == "7")
    #expect(order != DolibarrSupplierOrder(thirdPartyId: "2", ref: "PO2610-0001", projectId: "8", id: "1"))
}

@Test func agendaEventProjectIdRoundTrip() async throws {
    let json = """
    {
        "id": "1", "ref": "1", "label": "Call", "percentage": "0", "fulldayevent": "0",
        "datep": 1793228400, "datef": 1793232000, "fk_project": 7
    }
    """
    let decoder = JSONDecoder()
    let event = try decoder.decode(DolibarrAgendaEvent.self, from: Data(json.utf8))

    #expect(event.projectId == "7")
    #expect(DolibarrAgendaEvent(copying: event).projectId == "7")

    let redecoded = try decoder.decode(DolibarrAgendaEvent.self, from: JSONEncoder().encode(event))
    #expect(redecoded == event)

    let other = DolibarrAgendaEvent(copying: event)
    other.projectId = "8"
    #expect(other != event)
}

@Test func agendaEventContactsAssignedDecoding() async throws {
    let json = """
    {
        "id": "1", "ref": "1", "label": "Call", "percentage": "0", "fulldayevent": "0",
        "datep": 1793228400, "datef": 1793232000,
        "socpeopleassigned": {
            "12": { "id": "12", "mandatory": "0", "answer_status": "0", "transparency": "0" },
            "34": { "id": "34", "mandatory": "0", "answer_status": "0", "transparency": "0" }
        }
    }
    """
    let event = try JSONDecoder().decode(DolibarrAgendaEvent.self, from: Data(json.utf8))

    #expect(event.contactsAssigned?.keys.sorted() == ["12", "34"])
    #expect(event.contactsAssigned?["34"]?.id == "34")
    #expect(event.contactsAssigned?["34"]?.answerStatus == "0")
    #expect(event.contactId == nil)
    #expect(DolibarrAgendaEvent(copying: event).contactsAssigned == event.contactsAssigned)
}

@Test func agendaEventNoContactsAssignedDecoding() async throws {
    // Dolibarr sends an empty PHP array as [] rather than {}
    let json = """
    {
        "id": "1", "ref": "1", "label": "Call", "percentage": "0", "fulldayevent": "0",
        "datep": 1793228400, "datef": 1793232000, "socpeopleassigned": []
    }
    """
    let event = try JSONDecoder().decode(DolibarrAgendaEvent.self, from: Data(json.utf8))

    #expect(event.contactsAssigned == nil)
}

@Test func agendaEventContactsAssignedEncoding() async throws {
    let event = DolibarrAgendaEvent(
        label: "Call",
        contactsAssigned: ["12": DolibarrAgendaEventContactAssigned(id: "12")],
        contactId: "12"
    )
    let data = try JSONEncoder().encode(event)
    let encoded = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let contacts = try #require(encoded["socpeopleassigned"] as? [String: [String: Any]])

    // Dolibarr's create() reads the keys and update() reads each "id", so both must be the contact ID
    #expect(contacts.keys.sorted() == ["12"])
    #expect(contacts["12"]?["id"] as? String == "12")
    #expect(contacts["12"]?.count == 1)
    #expect(encoded["contact_id"] as? String == "12")

    // An empty dictionary is sent to remove all contacts, nil leaves them as they are
    let cleared = DolibarrAgendaEvent(label: "Call", contactsAssigned: [:])
    let clearedEncoded = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(cleared)) as? [String: Any])
    #expect((clearedEncoded["socpeopleassigned"] as? [String: Any])?.isEmpty == true)

    let untouched = DolibarrAgendaEvent(label: "Call")
    let untouchedEncoded = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(untouched)) as? [String: Any])
    #expect(untouchedEncoded["socpeopleassigned"] == nil)
    #expect(untouchedEncoded["contact_id"] == nil)
}

@Test func agendaEventContactsAssignedEquality() async throws {
    let event = DolibarrAgendaEvent(label: "Call", contactsAssigned: ["12": DolibarrAgendaEventContactAssigned(id: "12")], id: "1")
    let copy = DolibarrAgendaEvent(copying: event)
    #expect(copy == event)

    copy.contactsAssigned?["34"] = DolibarrAgendaEventContactAssigned(id: "34")
    #expect(copy != event)

    // contact_id is write-only, so it is ignored when comparing with an event decoded from Dolibarr
    let withContactId = DolibarrAgendaEvent(copying: event)
    withContactId.contactId = "12"
    #expect(withContactId == event)
    #expect(withContactId.contactId == "12")
}

@Test func agendaEventUserAssignedAnswerStatusRoundTrip() async throws {
    let json = """
    { "id": "3", "mandatory": "1", "answer_status": "1", "transparency": "1" }
    """
    let user = try JSONDecoder().decode(DolibarrAgendaEventUserAssigned.self, from: Data(json.utf8))
    #expect(user.answerStatus == "1")

    let encoded = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(user)) as? [String: Any])
    #expect(encoded["answer_status"] as? String == "1")
    #expect(encoded["answerStatus"] == nil)
}

@Test func warehouseProjectIdRoundTrip() async throws {
    let warehouse = DolibarrWarehouse(label: "Main", projectId: "7", id: "3", statusCode: "1")
    let redecoded = try JSONDecoder().decode(DolibarrWarehouse.self, from: JSONEncoder().encode(warehouse))

    #expect(redecoded.projectId == "7")
    #expect(redecoded == warehouse)
    #expect(DolibarrWarehouse(copying: warehouse).projectId == "7")
    #expect(warehouse != DolibarrWarehouse(label: "Main", projectId: "8", id: "3", statusCode: "1"))
}

@Test func productEncodesEditedSellAndBuyStatus() async throws {
    let json = #"{"id":"5","ref":"P1","label":"P","status":"1","status_buy":"1","type":"0"}"#
    let product = try JSONDecoder().decode(DolibarrProduct.self, from: Data(json.utf8))
    product.sellStatus = "0"
    product.buyStatus = "0"
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(product)) as? [String: Any])
    #expect(body["status"] as? String == "0")
    #expect(body["status_buy"] as? String == "0")
}

/// A service from `GET /products/{id}?includestockdata=1`, with the mixed numbers and strings Dolibarr returns:
/// `fetch()` casts `duration_value` and `cost_price` to floats, so they come as `2.0` and `12.0`.
private let productWithStandardFieldsJSON = #"""
{
    "id": "12", "ref": "SRV-1", "label": "Consulting", "status": "1", "status_buy": "0", "type": "1",
    "ref_ext": "EXT-12", "fk_unit": "4", "fk_default_bom": null, "fk_default_workstation": "2", "stockable_product": "0",
    "duration": "2h", "duration_value": 2.0, "duration_unit": "h", "mandatory_period": "1",
    "default_vat_code": "FR20", "localtax1_tx": "0.000", "localtax1_type": "0", "localtax2_tx": "1.500", "localtax2_type": "1",
    "cost_price": 12.0, "pmp": "10.00000000",
    "seuil_stock_alerte": "5", "desiredstock": "20", "stock_reel": 4, "stock_theorique": 3.5,
    "status_batch": "2", "sell_or_eat_by_mandatory": "1", "batch_mask": "SN{0000}",
    "customcode": "8471", "country_id": "1", "country_code": "FR", "state_id": "75",
    "weight": "1.2", "weight_units": 0, "length": "30", "length_units": -2, "width": "20", "width_units": "-2",
    "height": "10", "height_units": "-2", "surface": "0.06", "surface_units": "0", "volume": "6", "volume_units": "-3",
    "net_measure": "500", "net_measure_units": "-3",
    "accountancy_code_sell": "706000", "accountancy_code_sell_intra": "706200", "accountancy_code_sell_export": "706400",
    "accountancy_code_buy": "604000", "accountancy_code_buy_intra": "604200", "accountancy_code_buy_export": "604400"
}
"""#

@Test func decodeProductWithStandardFields() async throws {
    let product = try JSONDecoder().decode(DolibarrProduct.self, from: Data(productWithStandardFieldsJSON.utf8))

    #expect(product.type == .service)
    #expect(product.refExt == "EXT-12")
    #expect(product.unitId == "4")
    #expect(product.defaultBomId == nil)
    #expect(product.defaultWorkstationId == "2")
    #expect(product.stockableProduct == "0")

    #expect(product.duration == "2h")
    // A whole float decodes as "2" or "2.0" depending on the platform's JSON decoder
    #expect(product.durationValue.flatMap(Double.init) == 2)
    #expect(product.durationUnit == "h")
    #expect(product.mandatoryPeriod == "1")

    #expect(product.defaultVatCode == "FR20")
    #expect(product.localTax1Rate == "0.000")
    #expect(product.localTax1Type == "0")
    #expect(product.localTax2Rate == "1.500")
    #expect(product.localTax2Type == "1")
    #expect(product.costPrice.flatMap(Double.init) == 12)
    #expect(product.weightedAveragePrice == "10.00000000")

    #expect(product.stockAlertThreshold == "5")
    #expect(product.desiredStock == "20")
    #expect(product.realStock == "4")
    #expect(product.virtualStock == "3.5")

    #expect(product.batchStatus == "2")
    #expect(product.sellOrEatByMandatory == "1")
    #expect(product.batchMask == "SN{0000}")

    #expect(product.customsCode == "8471")
    #expect(product.countryId == "1")
    #expect(product.countryCode == "FR")
    #expect(product.stateId == "75")

    #expect(product.weight == "1.2")
    #expect(product.weightUnits == "0")
    #expect(product.length == "30")
    #expect(product.lengthUnits == "-2")
    #expect(product.width == "20")
    #expect(product.widthUnits == "-2")
    #expect(product.height == "10")
    #expect(product.heightUnits == "-2")
    #expect(product.surface == "0.06")
    #expect(product.surfaceUnits == "0")
    #expect(product.volume == "6")
    #expect(product.volumeUnits == "-3")
    #expect(product.netMeasure == "500")
    #expect(product.netMeasureUnits == "-3")

    #expect(product.accountancyCodeSell == "706000")
    #expect(product.accountancyCodeSellIntra == "706200")
    #expect(product.accountancyCodeSellExport == "706400")
    #expect(product.accountancyCodeBuy == "604000")
    #expect(product.accountancyCodeBuyIntra == "604200")
    #expect(product.accountancyCodeBuyExport == "604400")
}

@Test func decodeProductWithoutStandardFields() async throws {
    let json = #"{"id":"5","ref":"P1","label":"P","status":"1","status_buy":"1","type":"0"}"#
    let product = try JSONDecoder().decode(DolibarrProduct.self, from: Data(json.utf8))

    #expect(product.refExt == nil)
    #expect(product.durationValue == nil)
    #expect(product.costPrice == nil)
    #expect(product.realStock == nil)
    #expect(product.batchStatus == nil)
    #expect(product.weight == nil)
    #expect(product.accountancyCodeSell == nil)
    #expect(product.countryCode == nil)
}

@Test func encodeProductStandardFields() async throws {
    let product = try JSONDecoder().decode(DolibarrProduct.self, from: Data(productWithStandardFieldsJSON.utf8))
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(product)) as? [String: Any])

    #expect(body["ref_ext"] as? String == "EXT-12")
    #expect(body["fk_unit"] as? String == "4")
    #expect(body["fk_default_bom"] == nil)
    #expect(body["stockable_product"] as? String == "0")
    #expect((body["duration_value"] as? String).flatMap(Double.init) == 2)
    #expect(body["duration_unit"] as? String == "h")
    #expect(body["mandatory_period"] as? String == "1")
    #expect(body["default_vat_code"] as? String == "FR20")
    #expect(body["localtax2_tx"] as? String == "1.500")
    #expect(body["localtax2_type"] as? String == "1")
    #expect((body["cost_price"] as? String).flatMap(Double.init) == 12)
    #expect(body["seuil_stock_alerte"] as? String == "5")
    #expect(body["desiredstock"] as? String == "20")
    #expect(body["status_batch"] as? String == "2")
    #expect(body["batch_mask"] as? String == "SN{0000}")
    #expect(body["customcode"] as? String == "8471")
    #expect(body["country_id"] as? String == "1")
    #expect(body["state_id"] as? String == "75")
    #expect(body["weight"] as? String == "1.2")
    #expect(body["weight_units"] as? String == "0")
    #expect(body["net_measure_units"] as? String == "-3")
    #expect(body["accountancy_code_sell"] as? String == "706000")
    #expect(body["accountancy_code_buy_export"] as? String == "604400")

    // Read-only: Dolibarr computes them, and PUT /products/{id} refuses stock_reel
    #expect(body["duration"] == nil)
    #expect(body["pmp"] == nil)
    #expect(body["stock_reel"] == nil)
    #expect(body["stock_theorique"] == nil)
    #expect(body["country_code"] == nil)
}

@Test func productStandardFieldsRoundTripAndCopy() async throws {
    let product = try JSONDecoder().decode(DolibarrProduct.self, from: Data(productWithStandardFieldsJSON.utf8))
    let redecoded = try JSONDecoder().decode(DolibarrProduct.self, from: JSONEncoder().encode(product))

    #expect(redecoded == product)
    #expect(redecoded.durationValue == product.durationValue)
    #expect(redecoded.realStock == nil)

    let copy = DolibarrProduct(copying: product)
    #expect(copy == product)
    #expect(copy.realStock == "4")
    #expect(copy.countryCode == "FR")

    let edited = DolibarrProduct()
    edited.copy(product)
    #expect(edited == product)
    #expect(edited.weightedAveragePrice == "10.00000000")

    edited.durationValue = "3"
    #expect(edited != product)
    edited.durationValue = product.durationValue
    edited.accountancyCodeSell = "706100"
    #expect(edited != product)
}

@Test func productsDifferingOnlyInReadOnlyFieldsAreEqual() async throws {
    let product = try JSONDecoder().decode(DolibarrProduct.self, from: Data(productWithStandardFieldsJSON.utf8))
    let other = DolibarrProduct(copying: product)
    other.duration = "5d"
    other.weightedAveragePrice = "99"
    other.realStock = "100"
    other.virtualStock = "80"
    other.stockWarehouse = DolibarrProductStockWarehouse(stockReal: 3)
    other.countryCode = "BE"

    #expect(other == product)
    #expect(other.hashValue == product.hashValue)

    other.weight = "9"
    #expect(other != product)
}

@Test func productInitSetsStandardFields() async throws {
    let product = DolibarrProduct(
        ref: "SRV-2",
        typeCode: "1",
        label: "Support",
        durationValue: "1",
        durationUnit: "y",
        costPrice: "50",
        batchStatus: "0",
        weight: "2",
        weightUnits: "0",
        accountancyCodeSell: "706000"
    )
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(product)) as? [String: Any])

    #expect(body["duration_value"] as? String == "1")
    #expect(body["duration_unit"] as? String == "y")
    #expect(body["cost_price"] as? String == "50")
    #expect(body["status_batch"] as? String == "0")
    #expect(body["weight"] as? String == "2")
    #expect(body["weight_units"] as? String == "0")
    #expect(body["accountancy_code_sell"] as? String == "706000")
}

@Test func objectsWithStatusRoutesDontEncodeStatus() async throws {
    let project = DolibarrProject(id: "4", statusCode: "1")
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(project)) as? [String: Any])
    #expect(body["status"] == nil)
    #expect(body["statut"] == nil)
}

@Test func thirdPartyAndTaskEncodeStatus() async throws {
    let thirdParty = DolibarrThirdParty(id: "7", statusCode: "0")
    let thirdPartyBody = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(thirdParty)) as? [String: Any])
    #expect(thirdPartyBody["status"] as? String == "0")
    #expect(thirdPartyBody["statut"] == nil)

    let task = DolibarrTask(id: "9", statusCode: "2")
    let taskBody = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(task)) as? [String: Any])
    #expect(taskBody["status"] as? String == "2")
}

@Test func contactEncodesStatusAndLegacyStatut() async throws {
    let contact = makeContact()
    contact.statusCode = "0"
    let json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(contact)) as? [String: Any])
    #expect(json["status"] as? String == "0")
    #expect(json["statut"] as? String == "0")
    #expect(try JSONDecoder().decode(DolibarrContact.self, from: JSONEncoder().encode(contact)) == contact)
}

@Test func warehouseEncodesStatusAndLegacyStatut() async throws {
    let open = DolibarrWarehouse(label: "Main", statusCode: "1")
    let json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(open)) as? [String: Any])
    #expect(json["status"] as? String == "1")
    #expect(json["statut"] as? String == "1")

    let closed = DolibarrWarehouse(label: "Main", statusCode: "0")
    let closedJSON = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(closed)) as? [String: Any])
    #expect(closedJSON["statut"] as? String == "0")
}

@Test func interventionAndTaskDecodeNumericProjectId() async throws {
    let interventionJson = """
    { "id": "1", "socid": "2", "ref": "FI2504-0001", "lines": [], "fk_project": 7 }
    """
    let taskJson = """
    { "id": "1", "ref": "TK1", "label": "Build", "fk_project": 7, "fk_task_parent": "0" }
    """
    let decoder = JSONDecoder()

    #expect(try decoder.decode(DolibarrIntervention.self, from: Data(interventionJson.utf8)).projectId == "7")
    #expect(try decoder.decode(DolibarrTask.self, from: Data(taskJson.utf8)).projectId == "7")
}

@Test func commercialTransactionsPassRefToSuperclass() async throws {
    #expect(DolibarrQuote(ref: "PR2504-0001").ref == "PR2504-0001")
    #expect(DolibarrOrder(ref: "CO2504-0001").ref == "CO2504-0001")
    #expect(DolibarrInvoice(ref: "FA2504-0001").ref == "FA2504-0001")
    #expect(DolibarrSupplierOrder(ref: "PO2610-0001").ref == "PO2610-0001")
    #expect(DolibarrSupplierInvoice(ref: "SI2504-0001").ref == "SI2504-0001")
}

// MARK: - Contracts

@Test func decodeContract() async throws {
    let json = """
    {
        "id": "12",
        "socid": "26",
        "ref": "CT2610-0012",
        "status": 2,
        "total_ht": 90.5,
        "total_tva": 18.1,
        "total_ttc": 108.6,
        "fk_project": "4",
        "fk_contract_type": 1,
        "date_contrat": "1792101600",
        "date_validation": "",
        "ref_customer": "CUST-1",
        "ref_supplier": "SUP-1",
        "signed_status": 0,
        "commercial_signature_id": 3,
        "commercial_suivi_id": "0",
        "nbofservices": "2",
        "nbofservicesclosed": 0,
        "lines": [{
            "id": "1",
            "rang": "1",
            "fk_contrat": 12,
            "statut": "5",
            "tva_tx": 20,
            "subprice": 100,
            "remise_percent": 10,
            "total_ht": 90.5,
            "total_tva": 18.1,
            "total_ttc": 108.6,
            "fk_product": 38,
            "qty": 1,
            "desc": "Maintenance",
            "date_start": 1792101600,
            "date_end_real": "1792144800",
            "fk_user_cloture": 3,
            "fk_unit": "0",
            "commentaire": "Done"
        }]
    }
    """
    let decoder = JSONDecoder()
    let contract = try decoder.decode(DolibarrContract.self, from: Data(json.utf8))
    let line = try #require(contract.lines.first)

    #expect(contract.thirdPartyId == "26")
    #expect(contract.status == .contractClosed)
    #expect(contract.totalExclTax == "90.5")
    #expect(contract.projectId == "4")
    #expect(contract.contractType == "1")
    #expect(contract.dateContract == 1792101600)
    #expect(contract.dateContracted == Date(timeIntervalSince1970: 1792101600))
    #expect(contract.dateValidation == nil)
    #expect(contract.customerRef == "CUST-1")
    #expect(contract.supplierRef == "SUP-1")
    #expect(contract.signedStatus == "0")
    #expect(contract.salesSignatureUserId == "3")
    #expect(contract.salesFollowUpUserId == nil)
    #expect(contract.serviceCount == 2)
    #expect(contract.servicesClosedCount == 0)

    #expect(line.contractId == "12")
    #expect(line.status == .contractLineClosed)
    #expect(line.specialCode == "0")
    #expect(line.taxRate == "20")
    #expect(line.discountRate == "10")
    #expect(line.productId == "38")
    #expect(line.quantity == "1")
    #expect(line.description == "Maintenance")
    #expect(line.dateStarted == Date(timeIntervalSince1970: 1792101600))
    #expect(line.dateEndReal == 1792144800)
    #expect(line.userCloseId == "3")
    #expect(line.unitId == nil)
    #expect(line.comment == "Done")

    let redecoded = try decoder.decode(DolibarrContract.self, from: JSONEncoder().encode(contract))
    #expect(keepingStatus(of: contract, in: redecoded) == contract)
}

@Test func contractLineExpired() async throws {
    let past = Int(Date().timeIntervalSince1970) - 86_400
    let future = Int(Date().timeIntervalSince1970) + 86_400

    // Open with a planned end date in the past: expired, status stays open
    let expired = DolibarrContractLine(statusCode: "4", dateEnd: past)
    #expect(expired.isExpired)
    #expect(expired.status == .contractLineOpen)

    // Open with a future or no planned end date
    #expect(!DolibarrContractLine(statusCode: "4", dateEnd: future).isExpired)
    #expect(!DolibarrContractLine(statusCode: "4").isExpired)

    // Not open: never expired, even with a past end date
    #expect(!DolibarrContractLine(statusCode: "0", dateEnd: past).isExpired)
    #expect(!DolibarrContractLine(statusCode: "5", dateEnd: past).isExpired)

    // Decoded open line with a past planned end date, as Dolibarr sends it
    let json = """
    {
        "id": "2", "rang": "1", "fk_contrat": "1", "statut": "4", "status": "4",
        "tva_tx": "0.0000", "subprice": "0.00000000", "remise_percent": "0",
        "total_ht": "0.00000000", "total_tva": "0.00000000", "total_ttc": "0.00000000",
        "qty": "1", "date_end": "\(past)", "date_end_real": ""
    }
    """
    let decoded = try JSONDecoder().decode(DolibarrContractLine.self, from: Data(json.utf8))
    #expect(decoded.isExpired)
}

/// Live contract list from Dolibarr v24, trimmed to mapped and representative keys
@Test func decodeLiveContractsV24() async throws {
    let json = """
    [{
        "id": "1", "entity": "1", "import_key": null, "array_options": [], "array_languages": null,
        "contacts_ids": null, "contacts_ids_internal": null, "linkedObjectsIds": null, "fk_project": null,
        "ref": "CT2610-0001", "ref_ext": null, "statut": "1", "status": "1", "multicurrency_code": null,
        "model_pdf": null, "last_main_doc": "contract/(PROV1)/(PROV1).pdf", "note_public": null, "note_private": null,
        "total_ht": 0, "total_tva": 0, "total_localtax1": null, "total_localtax2": null, "total_ttc": 0,
        "lines": [{
            "id": "1", "entity": null, "import_key": null, "array_options": [], "ref": "S500", "statut": "4", "status": "4",
            "total_ht": "0.00000000", "total_tva": "0.00000000", "total_localtax1": "0.00000000",
            "total_localtax2": "0.00000000", "total_ttc": "0.00000000", "lines": null, "date_creation": null,
            "rowid": null, "fk_unit": null, "date_debut_prevue": null, "product_type": "1", "fk_product": "38",
            "desc": "", "description": "", "product_ref": "S500", "product_label": "Serv 500", "product_desc": "",
            "qty": "1", "remise_percent": "0", "info_bits": "0", "special_code": null, "subprice": "0.00000000",
            "subprice_ttc": null, "tva_tx": "0.0000", "fk_contrat": "1", "type": "1", "label": null,
            "date_commande": null, "date_start": "", "date_start_real": 1792144800, "date_end": "", "date_end_real": "",
            "vat_src_code": null, "fk_user_author": "0", "fk_user_ouverture": "3", "fk_user_cloture": null,
            "commentaire": null, "rang": "1"
        }],
        "date_creation": 1792101600, "date_validation": null, "date_modification": null, "tms": null,
        "extraparams": null, "ref_customer": null, "from": null, "ref_supplier": null, "socid": "26", "fk_soc": "26",
        "fk_user_author": null, "user_author_id": "3", "date_contrat": 1792101600, "commercial_signature_id": "3",
        "fk_commercial_signature": null, "commercial_suivi_id": "3", "fk_commercial_suivi": null, "nbofservices": 1,
        "nbofserviceswait": 0, "nbofservicesopened": 1, "nbofservicesexpired": 0, "nbofservicesclosed": 0,
        "signed_status": "0"
    }]
    """
    let decoder = JSONDecoder()
    let contracts = try decoder.decode([DolibarrContract].self, from: Data(json.utf8))
    let contract = try #require(contracts.first)
    let line = try #require(contract.lines.first)

    #expect(contract.ref == "CT2610-0001")
    #expect(contract.statusCode == "1")
    #expect(contract.status == .validated)
    #expect(contract.thirdPartyId == "26")
    #expect(contract.totalExclTax == "0")
    #expect(contract.totalTax == "0")
    #expect(contract.totalInclTax == "0")
    #expect(contract.projectId == nil)
    #expect(contract.arrayOptions == nil)
    #expect(contract.dateCreation == contract.dateContract)
    #expect(contract.userAuthorId == "3")
    #expect(contract.servicesOpenCount == 1)

    #expect(line.status == .contractLineOpen)
    #expect(line.specialCode == "0")
    #expect(line.dateStart == nil)
    #expect(line.dateStartReal == 1792144800)
    #expect(line.dateEnd == nil)
    #expect(line.userOpenId == "3")
    #expect(line.productRef == "S500")

    let redecoded = try decoder.decode([DolibarrContract].self, from: JSONEncoder().encode(contracts))
    #expect(zip(contracts, redecoded).map { keepingReadOnlyFields(of: $0, in: $1) } == contracts)
}

/// Live contract list from Dolibarr v21, trimmed to mapped and representative keys
@Test func decodeLiveContractsV21() async throws {
    let json = """
    [{
        "module": null, "id": "1", "entity": "1", "import_key": null,
        "array_options": {
            "options_label": null,
            "options_trainingsession_type": "1",
            "options_trainingsession_location": "Centre",
            "options_trainingsession_opco_financing": null
        },
        "contacts_ids": null, "linkedObjectsIds": null, "fk_project": null, "ref": "CT2603-0001", "statut": "1",
        "status": "1", "multicurrency_code": null, "last_main_doc": "contract/CT2603-0001/CT2603-0001.pdf",
        "note_public": null, "note_private": null, "total_ht": 90, "total_tva": 18, "total_localtax1": null,
        "total_localtax2": null, "total_ttc": 108,
        "lines": [{
            "module": null, "id": "2", "entity": null, "array_options": [], "ref": "entretien", "statut": "4", "status": "4",
            "total_ht": "90.00000000", "total_tva": "18.00000000", "total_localtax1": "0.00000000",
            "total_localtax2": "0.00000000", "total_ttc": "108.00000000", "lines": null, "fk_unit": null,
            "product_type": "1", "fk_product": "4", "desc": "", "description": "", "product_ref": "entretien",
            "product_label": "entretien", "qty": "1", "remise_percent": "10", "special_code": null,
            "subprice": "100.00000000", "tva_tx": "20.0000", "fk_contrat": "1", "date_start": "",
            "date_start_real": 1772492400, "date_end": "", "date_end_real": "", "vat_src_code": "", "price": "100",
            "fk_user_author": "0", "fk_user_ouverture": "1", "fk_user_cloture": null, "commentaire": null, "rang": "1"
        }],
        "date_creation": 1772492400, "date_validation": null, "ref_customer": null, "ref_supplier": null, "socid": "2",
        "fk_soc": "2", "user_author_id": "1", "date_contrat": 1772492400, "commercial_signature_id": "1",
        "commercial_suivi_id": "1", "nbofservices": 1, "nbofserviceswait": 0, "nbofservicesopened": 1,
        "nbofservicesexpired": 0, "nbofservicesclosed": 0, "signed_status": "0"
    }]
    """
    let decoder = JSONDecoder()
    let contracts = try decoder.decode([DolibarrContract].self, from: Data(json.utf8))
    let contract = try #require(contracts.first)
    let line = try #require(contract.lines.first)

    #expect(contract.totalExclTax == "90")
    #expect(contract.totalTax == "18")
    #expect(contract.totalInclTax == "108")
    #expect(contract.pdfModel == nil)
    #expect(contract.arrayOptions?["trainingsession_type"] == .string("1"))
    #expect(contract.arrayOptions?["trainingsession_location"] == .string("Centre"))
    #expect(contract.arrayOptions?["options_trainingsession_type"] == nil)

    #expect(line.id == "2")
    #expect(line.discountRate == "10")
    #expect(line.unitPriceExclTax == "100.00000000")
    #expect(line.unitPriceInclTax == nil)
    #expect(line.taxRate == "20.0000")
    #expect(line.totalInclTax == "108.00000000")
    #expect(line.dateStartReal == 1772492400)

    let redecoded = try decoder.decode([DolibarrContract].self, from: JSONEncoder().encode(contracts))
    #expect(zip(contracts, redecoded).map { keepingReadOnlyFields(of: $0, in: $1) } == contracts)
}

@Test func decodeContractWithoutLines() async throws {
    let json = """
    { "id": "1", "socid": "26", "ref": "CT1", "status": "0", "total_ht": 0, "total_tva": 0, "total_ttc": 0 }
    """
    let contract = try JSONDecoder().decode(DolibarrContract.self, from: Data(json.utf8))

    #expect(contract.lines.isEmpty)
    #expect(contract.status == .draft)
}

@Test func contractLineFallsBackToDescriptionKey() async throws {
    let json = """
    {
        "id": "1", "rang": "1", "fk_contrat": "1", "status": "0", "tva_tx": "0", "subprice": "0",
        "remise_percent": "0", "total_ht": "0", "total_tva": "0", "total_ttc": "0",
        "description": "Support"
    }
    """
    let line = try JSONDecoder().decode(DolibarrContractLine.self, from: Data(json.utf8))

    #expect(line.description == "Support")
    #expect(line.status == .contractLineInactive)
}

@Test func contractLineBuyingPrice() async throws {
    func json(_ fields: String) -> Data {
        Data("""
        {
            "id": "1", "rang": "1", "fk_contrat": "1", "status": "0", "tva_tx": "0", "subprice": "100",
            "remise_percent": "0", "total_ht": "100", "total_tva": "0", "total_ttc": "100"\(fields)
        }
        """.utf8)
    }
    let decoder = JSONDecoder()
    let line = try decoder.decode(
        DolibarrContractLine.self,
        from: json(#", "pa_ht": "60.00000000", "fk_fournprice": 15"#)
    )

    #expect(line.buyPriceExclTax == "60.00000000")
    #expect(line.buyPriceExclTaxValue == 60)
    #expect(line.supplierPriceId == "15")

    // Adding a line reads fk_fournprice, updating one reads fk_fourn_price
    let data = try JSONEncoder().encode(line)
    let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    #expect(body["pa_ht"] as? String == "60.00000000")
    #expect(body["fk_fournprice"] as? String == "15")
    #expect(body["fk_fourn_price"] as? String == "15")
    #expect(try decoder.decode(DolibarrContractLine.self, from: data) == line)

    let copy = DolibarrContractLine(copying: line)
    #expect(copy == line)
    copy.buyPriceExclTax = "70"
    #expect(copy != line)
    copy.copy(line)
    #expect(copy == line)
    copy.supplierPriceId = nil
    #expect(copy != line)

    for fields in ["", #", "pa_ht": null, "fk_fournprice": null"#, #", "pa_ht": "", "fk_fournprice": "0""#] {
        let empty = try decoder.decode(DolibarrContractLine.self, from: json(fields))
        #expect(empty.buyPriceExclTax == nil)
        #expect(empty.supplierPriceId == nil)
    }
}

@Test func contractAndLineStatusesUseTheirOwnCodes() async throws {
    #expect(DolibarrContract(statusCode: "0").status == .draft)
    #expect(DolibarrContract(statusCode: "1").status == .validated)
    #expect(DolibarrContract(statusCode: "2").status == .contractClosed)
    #expect(DolibarrContract(statusCode: "4").status == .unknown)

    #expect(DolibarrContractLine(statusCode: "0").status == .contractLineInactive)
    #expect(DolibarrContractLine(statusCode: "4").status == .contractLineOpen)
    #expect(DolibarrContractLine(statusCode: "5").status == .contractLineClosed)
    #expect(DolibarrContractLine(statusCode: "1").status == .unknown)
}

private func makeContract() -> DolibarrContract {
    DolibarrContract(
        lines: [DolibarrContractLine(contractId: "5", statusCode: "4", quantity: "1", id: "51", rang: "1")],
        dateContract: 1700000000,
        thirdPartyId: "7",
        statusCode: "1",
        ref: "CT2026-0001",
        projectId: "3",
        linkedObjectsIds: ["commande": ["1": "2"]],
        id: "5"
    )
}

@Test func contractCopyIsEqualWithSameHash() async throws {
    let contract = makeContract()
    let copy = DolibarrContract(copying: contract)

    #expect(copy == contract)
    #expect(copy.hashValue == contract.hashValue)
    #expect(AnyHashable(copy) == AnyHashable(contract))
    #expect(copy.ref == "CT2026-0001")
    #expect(copy.projectId == "3")

    let target = DolibarrContract()
    target.copy(contract)
    #expect(target == contract)
}

@Test func contractsDifferingInSubclassOrCommercialFieldsAreNotEqual() async throws {
    let contract = makeContract()

    let redated = DolibarrContract(copying: contract)
    redated.dateContract = 1700000001
    #expect(redated != contract)
    #expect(AnyHashable(redated) != AnyHashable(contract))
    #expect((redated as CommonBusinessObject) != (contract as CommonBusinessObject))

    let renamed = DolibarrContract(copying: contract)
    renamed.ref = "CT2026-0002"
    #expect(renamed != contract)
    #expect((renamed as CommonBusinessObject) != (contract as CommonBusinessObject))
}

@Test func contractLinesDifferingInSubclassOrCommercialFieldsAreNotEqual() async throws {
    let line = DolibarrContractLine(contractId: "5", statusCode: "4", quantity: "1", id: "51", rang: "1")
    let copy = DolibarrContractLine(copying: line)

    #expect(copy == line)
    #expect(copy.hashValue == line.hashValue)

    let closed = DolibarrContractLine(copying: line)
    closed.statusCode = "5"
    #expect(closed != line)
    #expect(AnyHashable(closed) != AnyHashable(line))
    #expect((closed as CommonBusinessObjectLine) != (line as CommonBusinessObjectLine))

    let requantified = DolibarrContractLine(copying: line)
    requantified.quantity = "3"
    #expect(requantified != line)

    let orderLine = DolibarrOrderLine(id: "51", rang: "1")
    #expect((DolibarrContractLine(id: "51", rang: "1") as CommonBusinessObjectLine) != (orderLine as CommonBusinessObjectLine))
}

@Test func commercialLinesDecodeNumericFieldsAndMissingSpecialCode() async throws {
    let json = """
    {
        "id": "1", "rang": "1", "fk_commande": "8", "tva_tx": 20, "subprice": 100, "remise_percent": 10.5,
        "total_ht": 90, "total_tva": 18, "total_ttc": 108, "fk_product": 38, "qty": 2
    }
    """
    let line = try JSONDecoder().decode(DolibarrOrderLine.self, from: Data(json.utf8))

    #expect(line.specialCode == "0")
    #expect(line.taxRate == "20")
    #expect(line.discountRate == "10.5")
    #expect(line.totalExclTax == "90")
    #expect(line.totalTax == "18")
    #expect(line.totalInclTax == "108")
    #expect(line.productId == "38")
    #expect(line.quantity == "2")
}

@Test func commercialTransactionsExposeLinkedContractIds() async throws {
    let order = DolibarrOrder()
    order.linkedObjectsIds = ["contrat": ["3": "1"]]

    #expect(order.linkedContractIds == ["3": "1"])
    #expect(DolibarrOrder().linkedContractIds == nil)
}

@Test func decodeContractUserPermissions() async throws {
    let json = """
    {
        "user": {
            "user": {"lire": 1},
            "self": {"creer": 1},
            "user_advance": {"readperms": 1},
            "self_advance": {"readperms": 1},
            "group_advance": {"read": 1}
        },
        "contrat": {
            "lire": 1,
            "creer": 1,
            "activer": 1,
            "desactiver": 1,
            "supprimer": 1
        }
    }
    """
    let decoder = JSONDecoder()
    let permissions = try decoder.decode(DolibarrUserPermissions.self, from: Data(json.utf8))
    let contract = try #require(permissions.contrat)

    #expect(contract.lire == 1)
    #expect(contract.creer == 1)
    #expect(contract.activer == 1)
    #expect(contract.desactiver == 1)
    #expect(contract.supprimer == 1)

    let redecoded = try decoder.decode(DolibarrUserPermissions.self, from: JSONEncoder().encode(permissions))
    #expect(redecoded == permissions)
}

/// `GET /setup/dictionary/availability` response (`rowid` as string or integer)
@Test func decodeAvailabilities() async throws {
    let json = """
    [
        { "rowid": "1", "code": "AV_1D", "label": "1 jour", "type_duration": "d", "qty": "1" },
        { "rowid": 7, "code": "AV_2W", "label": "2 semaines", "type_duration": "w", "qty": "2" }
    ]
    """
    let availabilities = try JSONDecoder().decode([DolibarrAvailability].self, from: Data(json.utf8))

    #expect(availabilities.count == 2)
    #expect(availabilities[0] == DolibarrAvailability(id: "1", code: "AV_1D", label: "1 jour"))
    #expect(availabilities[1] == DolibarrAvailability(id: "7", code: "AV_2W", label: "2 semaines"))
}

/// `GET /setup/dictionary/ordering_origins` response (`rowid` as string or integer)
@Test func decodeBusinessOrigins() async throws {
    let json = """
    [
        { "rowid": "1", "code": "SRC_INTE", "label": "Site web" },
        { "rowid": 5, "code": "SRC_COMM", "label": "Contact commercial" }
    ]
    """
    let origins = try JSONDecoder().decode([DolibarrBusinessOrigin].self, from: Data(json.utf8))

    #expect(origins.count == 2)
    #expect(origins[0] == DolibarrBusinessOrigin(id: "1", code: "SRC_INTE", label: "Site web"))
    #expect(origins[1] == DolibarrBusinessOrigin(id: "5", code: "SRC_COMM", label: "Contact commercial"))
}

/// `GET /thirdparties/{id}/representatives?mode=0` response (full user objects, null first name)
@Test func decodeRepresentatives() async throws {
    let json = """
    [
        { "id": "1", "login": "admin", "lastname": "Mead", "firstname": "William", "email": "admin@example.com" },
        { "id": 2, "login": "sales", "lastname": "Sales", "firstname": null }
    ]
    """
    let representatives = try JSONDecoder().decode([DolibarrRepresentative].self, from: Data(json.utf8))

    #expect(representatives.count == 2)
    #expect(representatives[0] == DolibarrRepresentative(id: "1", lastname: "Mead", firstname: "William"))
    #expect(representatives[1] == DolibarrRepresentative(id: "2", lastname: "Sales", firstname: ""))
}

/// `GET /documents/download` response
@Test func decodeDownloadedDocument() async throws {
    let json = """
    {
        "filename": "PR2401-0001.pdf",
        "content-type": "application/pdf",
        "filesize": 5,
        "content": "SGVsbG8=",
        "encoding": "base64"
    }
    """
    let document = try JSONDecoder().decode(DolibarrDownloadedDocument.self, from: Data(json.utf8))

    #expect(document.filename == "PR2401-0001.pdf")
    #expect(document.contentType == "application/pdf")
    #expect(document.filesize == 5)
    #expect(document.encoding == "base64")
    #expect(document.data == Data("Hello".utf8))
}

/// `GET /documents/download` response missing the content type fails to decode
@Test func decodeDownloadedDocumentMissingContentTypeFails() async throws {
    let json = """
    { "filename": "a.pdf", "filesize": 0, "content": "", "encoding": "base64" }
    """
    #expect(throws: DecodingError.self) {
        try JSONDecoder().decode(DolibarrDownloadedDocument.self, from: Data(json.utf8))
    }
}

/// `GET /lareponse/articles/{id}/token` response
@Test func decodeLaReponseArticleToken() async throws {
    let json = """
    { "id": 12, "publish_token": "a1b2c3" }
    """
    let token = try JSONDecoder().decode(LaReponseArticleToken.self, from: Data(json.utf8))

    #expect(token == LaReponseArticleToken(id: 12, publishToken: "a1b2c3"))
}

/// `GET /setup/company` response from Dolibarr 18 (no currency code, int IDs, empty values)
@Test func decodeOrganizationV18() async throws {
    let json = """
    {
        "module": "societe",
        "id": 0,
        "entity": 1,
        "name": "Doli Test 18",
        "address": "1 rue de la Paix",
        "zip": "75002",
        "town": "Paris",
        "state_id": 12,
        "state_code": "75",
        "country_id": 1,
        "country_code": "FR",
        "phone": "",
        "email": "contact@example.com",
        "tva_intra": "FR12345678901",
        "socialnetworks": [],
        "logo": "logo.png",
        "logo_small": "logo_small.png",
        "logo_mini": "",
        "logo_squarred": "",
        "logo_squarred_small": "",
        "logo_squarred_mini": ""
    }
    """
    let organization = try JSONDecoder().decode(DolibarrOrganization.self, from: Data(json.utf8))

    #expect(organization.name == "Doli Test 18")
    #expect(organization.stateId == "12")
    #expect(organization.countryId == "1")
    #expect(organization.currencyCode == nil)
    #expect(organization.phone == nil)
    #expect(organization.vatNumber == "FR12345678901")
    #expect(organization.logoMini == nil)
    #expect(organization.preferredLogoOriginalFile == "logos/thumbs/logo_small.png")
}

/// `GET /setup/company` live response from Dolibarr 22 without a logo
@Test func decodeOrganizationV22() async throws {
    let json = """
    {
      "module": "societe",
      "id": 0,
      "entity": 1,
      "import_key": null,
      "array_options": [],
      "array_languages": null,
      "contacts_ids": null,
      "contacts_ids_internal": null,
      "linkedObjectsIds": null,
      "canvas": null,
      "fk_project": null,
      "user": null,
      "origin_type": null,
      "origin_id": null,
      "ref": null,
      "ref_ext": null,
      "statut": null,
      "status": 1,
      "country_id": 1,
      "country_code": "FR",
      "state_id": 0,
      "region_id": null,
      "barcode_type": null,
      "barcode_type_coder": null,
      "mode_reglement_id": null,
      "cond_reglement_id": null,
      "demand_reason_id": null,
      "transport_mode_id": null,
      "shipping_method_id": null,
      "shipping_method": null,
      "fk_multicurrency": null,
      "multicurrency_code": null,
      "multicurrency_tx": null,
      "multicurrency_total_ht": null,
      "multicurrency_total_tva": null,
      "multicurrency_total_localtax1": null,
      "multicurrency_total_localtax2": null,
      "multicurrency_total_ttc": null,
      "last_main_doc": null,
      "fk_account": null,
      "note_public": null,
      "note_private": "",
      "actiontypecode": null,
      "name": "Doli Test 22 1",
      "civility_code": null,
      "date_creation": null,
      "date_validation": null,
      "date_modification": null,
      "tms": null,
      "date_cloture": null,
      "user_author": null,
      "user_creation": null,
      "user_creation_id": null,
      "user_valid": null,
      "user_validation": null,
      "user_validation_id": null,
      "user_closing_id": null,
      "user_modification": null,
      "user_modification_id": null,
      "fk_user_creat": null,
      "fk_user_modif": null,
      "specimen": 0,
      "totalpaid": null,
      "extraparams": [],
      "product": null,
      "deposit_percent": null,
      "retained_warranty_fk_cond_reglement": null,
      "warehouse_id": null,
      "SupplierCategories": [],
      "prefixCustomerIsRequired": null,
      "name_alias": null,
      "particulier": null,
      "phone": "0665240151",
      "phone_mobile": "",
      "fax": "",
      "email": "",
      "no_email": null,
      "skype": null,
      "twitter": null,
      "facebook": null,
      "linkedin": null,
      "url": "",
      "barcode": null,
      "idprof1": "",
      "siren": null,
      "idprof2": "",
      "siret": null,
      "idprof3": "",
      "ape": null,
      "idprof4": "",
      "idprof5": "",
      "idprof6": "",
      "idprof7": "",
      "idprof8": "",
      "idprof9": "",
      "idprof10": "",
      "socialobject": "",
      "tva_assuj": 1,
      "tva_intra": "",
      "vat_reverse_charge": 0,
      "localtax1_assuj": 0,
      "localtax1_value": null,
      "localtax2_assuj": 0,
      "localtax2_value": null,
      "managers": "",
      "capital": 0,
      "typent_id": 0,
      "typent_code": null,
      "remise_percent": null,
      "remise_supplier_percent": null,
      "code_client": null,
      "code_fournisseur": null,
      "code_compta_client": null,
      "accountancy_code_customer_general": null,
      "accountancy_code_customer": null,
      "code_compta_fournisseur": null,
      "accountancy_code_supplier_general": null,
      "accountancy_code_supplier": null,
      "code_compta_product": null,
      "stcomm_id": null,
      "stcomm_picto": null,
      "status_prospect_label": null,
      "price_level": null,
      "outstanding_limit": null,
      "order_min_amount": null,
      "supplier_order_min_amount": null,
      "commercial_id": null,
      "parent": null,
      "default_lang": "fr_FR",
      "ip": null,
      "webservices_url": null,
      "webservices_key": null,
      "logo": "",
      "logo_small": "",
      "logo_mini": "",
      "logo_squarred": "",
      "logo_squarred_small": "",
      "logo_squarred_mini": "",
      "accountancy_code_sell": null,
      "accountancy_code_buy": null,
      "currency_code": "EUR",
      "fk_warehouse": null,
      "termsofsale": "",
      "partnerships": [],
      "bank_account": null,
      "code_compta": null,
      "socialnetworks": [],
      "address": "",
      "zip": "",
      "town": ""
    }
    """
    let organization = try JSONDecoder().decode(DolibarrOrganization.self, from: Data(json.utf8))

    #expect(organization.name == "Doli Test 22 1")
    #expect(organization.countryId == "1")
    #expect(organization.countryCode == "FR")
    #expect(organization.stateId == nil)
    #expect(organization.currencyCode == "EUR")
    #expect(organization.defaultLanguage == "fr_FR")
    #expect(organization.phone == "0665240151")
    #expect(organization.phoneMobile == nil)
    #expect(organization.email == nil)
    #expect(organization.address == nil)
    for variant in DolibarrOrganization.LogoVariant.allCases {
        #expect(organization.logoOriginalFile(variant) == nil)
    }
    #expect(organization.preferredLogoOriginalFile == nil)
}

/// `GET /setup/company` response with string IDs and logos
@Test func decodeOrganizationWithLogo() async throws {
    let json = """
    {
        "name": "M34D",
        "country_id": "1",
        "state_id": "0",
        "currency_code": "EUR",
        "logo": "mylogo.png",
        "logo_small": "mylogo_small.png",
        "logo_mini": "mylogo_mini.png",
        "logo_squarred": "mysquare.png",
        "logo_squarred_small": "mysquare_small.png",
        "logo_squarred_mini": "mysquare_mini.png"
    }
    """
    let organization = try JSONDecoder().decode(DolibarrOrganization.self, from: Data(json.utf8))

    #expect(organization.countryId == "1")
    #expect(organization.stateId == nil)
    #expect(organization.logo == "mylogo.png")
    #expect(organization.logoSmall == "mylogo_small.png")
    #expect(organization.logoSquarredMini == "mysquare_mini.png")
}

/// Organization logo original files and preferred logo order
@Test func organizationLogoOriginalFile() async throws {
    let organization = DolibarrOrganization(
        name: "M34D",
        logo: "a.png",
        logoSmall: "a_small.png",
        logoMini: "a_mini.png",
        logoSquarred: "s.png",
        logoSquarredSmall: "s_small.png",
        logoSquarredMini: "s_mini.png"
    )

    #expect(DolibarrOrganization.documentModulePart == "mycompany")
    #expect(organization.logoOriginalFile(.main) == "logos/a.png")
    #expect(organization.logoOriginalFile(.small) == "logos/thumbs/a_small.png")
    #expect(organization.logoOriginalFile(.mini) == "logos/thumbs/a_mini.png")
    #expect(organization.logoOriginalFile(.squarred) == "logos/s.png")
    #expect(organization.logoOriginalFile(.squarredSmall) == "logos/thumbs/s_small.png")
    #expect(organization.logoOriginalFile(.squarredMini) == "logos/thumbs/s_mini.png")
    #expect(organization.preferredLogoOriginalFile == "logos/thumbs/a_small.png")

    #expect(DolibarrOrganization(logo: "a.png", logoSquarredSmall: "s_small.png").preferredLogoOriginalFile == "logos/a.png")
    #expect(DolibarrOrganization(logoSquarred: "s.png", logoSquarredSmall: "s_small.png").preferredLogoOriginalFile == "logos/thumbs/s_small.png")
    #expect(DolibarrOrganization(logoSquarred: "s.png").preferredLogoOriginalFile == "logos/s.png")
    #expect(DolibarrOrganization(logo: "").logoOriginalFile(.main) == nil)
    #expect(DolibarrOrganization().preferredLogoOriginalFile == nil)
}

/// Organization encodes and decodes to an equal value, for caching
@Test func organizationRoundTrip() async throws {
    let organization = DolibarrOrganization(
        name: "M34D",
        town: "Paris",
        stateId: "12",
        countryId: "1",
        countryCode: "FR",
        currencyCode: "EUR",
        logo: "mylogo.png",
        logoSmall: "mylogo_small.png"
    )
    let data = try JSONEncoder().encode(organization)
    let decoded = try JSONDecoder().decode(DolibarrOrganization.self, from: data)

    #expect(decoded == organization)
}

/// Live `GET /multicompany` response from Dolibarr 22.0.4 with Multicompany 22.0.0
@Test func decodeLiveMulticompanyEntitiesV22() async throws {
    let json = """
    [
     {"module":null,"id":"1","entity":[],"array_options":[],"country_id":"1","country_code":"FR","label":"dolitest22 1","description":"Entité maître, ne peut pas être supprimée","url":null,"currency_code":"EUR","language_code":"fr_FR","options":[],"options_json":null,"entities":[],"visible":"1","active":"1","currency":null},
     {"module":null,"id":"2","entity":[],"array_options":[],"country_id":"1","country_code":"FR","state_id":"0","label":"dolitest22 2","description":"","url":null,"currency_code":"EUR","language_code":"fr_FR","options":[],"options_json":null,"entities":[],"visible":"1","active":"1","currency":null},
     {"module":null,"id":"3","entity":[],"array_options":[],"country_id":"","country_code":"","state_id":"0","label":"dolitest22 3","description":"","url":null,"currency_code":"EUR","language_code":"auto","options":[],"options_json":null,"entities":[],"visible":"0","active":"1","currency":null}
    ]
    """
    let entities = try JSONDecoder().decode([MulticompanyEntity].self, from: Data(json.utf8))

    #expect(entities.count == 3)
    #expect(entities.map(\.id) == ["1", "2", "3"])
    #expect(entities[0].label == "dolitest22 1")
    #expect(entities[0].description == "Entité maître, ne peut pas être supprimée")
    #expect(entities[0].countryId == "1")
    #expect(entities[0].countryCode == "FR")
    #expect(entities[0].currencyCode == "EUR")
    #expect(entities[0].visible == "1")
    #expect(entities[0].active == "1")
    #expect(entities[2].countryId == "")
    #expect(entities[2].countryCode == "")
    #expect(entities[2].visible == "0")
    #expect(entities[2].active == "1")
    #expect(entities.allSatisfy { $0.arrayOptions == nil })
}

/// Multicompany entities with null or missing optional fields must not break the list
@Test func decodeMulticompanyEntitiesWithNullAndMissingFields() async throws {
    let json = """
    [
     {"id":"1","label":"Null fields","description":null,"country_id":null,"country_code":null,"currency_code":null,"visible":null,"active":"1","array_options":[]},
     {"id":4,"label":"Minimal"}
    ]
    """
    let entities = try JSONDecoder().decode([MulticompanyEntity].self, from: Data(json.utf8))

    #expect(entities.count == 2)
    #expect(entities[0] == MulticompanyEntity(id: "1", label: "Null fields", active: "1"))
    #expect(entities[1] == MulticompanyEntity(id: "4", label: "Minimal"))
}

/// Live `GET /multicompany` response from Dolibarr 18 with Multicompany 18.0.7
@Test func decodeLiveMulticompanyEntitiesV18() async throws {
    let json = """
    [
      {
        "id": "1",
        "label": "Master entity",
        "description": "Master entity, can not be deleted",
        "currency_code": "EUR",
        "language_code": "en_US",
        "options": [],
        "options_json": null,
        "entity": [],
        "entities": [],
        "visible": "1",
        "active": "1",
        "currency": null,
        "module": null,
        "array_options": [],
        "array_languages": null,
        "contacts_ids": null,
        "linked_objects": null,
        "oldref": null,
        "status": null,
        "country_id": "1",
        "country_code": "FR",
        "region_id": null,
        "demand_reason_id": null,
        "transport_mode_id": null,
        "shipping_method": null,
        "multicurrency_code": null,
        "multicurrency_tx": null,
        "model_pdf": null,
        "last_main_doc": null,
        "fk_bank": null,
        "lines": null,
        "date_creation": null,
        "date_validation": null,
        "date_modification": null,
        "date_update": null,
        "date_cloture": null,
        "user_author": null,
        "user_creation": null,
        "user_creation_id": null,
        "user_valid": null,
        "user_validation": null,
        "user_validation_id": null,
        "user_closing_id": null,
        "user_modification": null,
        "user_modification_id": null,
        "fk_user_creat": null,
        "fk_user_modif": null,
        "specimen": 0,
        "labelStatus": null,
        "showphoto_on_popup": null,
        "nb": [],
        "output": null,
        "extraparams": []
      }
    ]
    """
    let entities = try JSONDecoder().decode([MulticompanyEntity].self, from: Data(json.utf8))

    #expect(entities.count == 1)
    #expect(entities[0] == MulticompanyEntity(
        id: "1",
        label: "Master entity",
        description: "Master entity, can not be deleted",
        countryId: "1",
        countryCode: "FR",
        currencyCode: "EUR",
        visible: "1",
        active: "1"
    ))
}

// MARK: - Computed value properties

@Test func commercialTransactionTotalValuesParseStrings() async throws {
	let order = DolibarrOrder(totalExclTax: "1000.50000000", totalTax: "200.1", totalInclTax: "1200.60")
	#expect(order.totalExclTaxValue == 1000.5)
	#expect(order.totalTaxValue == 200.1)
	#expect(order.totalInclTaxValue == 1200.6)
}

@Test func commercialTransactionTotalValuesDefaultToZero() async throws {
	let order = DolibarrOrder(totalExclTax: "", totalTax: "abc", totalInclTax: "")
	#expect(order.totalExclTaxValue == 0)
	#expect(order.totalTaxValue == 0)
	#expect(order.totalInclTaxValue == 0)
}

@Test func commercialTransactionLineValues() async throws {
	let line = DolibarrOrderLine(
		taxRate: "20.000",
		unitPriceExclTax: "50.00000000",
		discountRate: "10",
		totalExclTax: "90.00",
		totalInclTax: "108.00",
		totalTax: "18.00",
		quantity: "2"
	)
	#expect(line.unitPriceExclTaxValue == 50)
	#expect(line.taxRateFraction == 0.2)
	#expect(abs(line.unitPriceInclTaxValue - 60) < 0.000001)
	#expect(line.discountFraction == 0.1)
	#expect(line.quantityValue == 2)
	#expect(line.totalExclTaxValue == 90)
	#expect(line.totalTaxValue == 18)
	#expect(line.totalInclTaxValue == 108)
}

@Test func commercialTransactionLineValuesDefaultToZero() async throws {
	let line = DolibarrOrderLine(taxRate: "", unitPriceExclTax: "", discountRate: "", quantity: nil)
	#expect(line.unitPriceExclTaxValue == 0)
	#expect(line.unitPriceInclTaxValue == 0)
	#expect(line.taxRateFraction == 0)
	#expect(line.discountFraction == 0)
	#expect(line.quantityValue == 0)
}

@Test func orderDatesConvertTimestamps() async throws {
	let order = DolibarrOrder(dateCreation: 1700000000, dateOrder: nil, dateValidation: 1700000100, deliveryDate: 1700100000)
	#expect(order.dateCreated == Date(timeIntervalSince1970: 1700000000))
	#expect(order.dateOrdered == nil)
	#expect(order.dateValidated == Date(timeIntervalSince1970: 1700000100))
	#expect(order.dateDelivery == Date(timeIntervalSince1970: 1700100000))
}

@Test func projectUsageFlagsAndDates() async throws {
	let project = DolibarrProject(usageLead: 1, usageTask: 0, usageBillTime: 1, usageOrganizeEvent: 0)
	#expect(project.usesLeads)
	#expect(!project.usesTasks)
	#expect(project.usesBillTime)
	#expect(!project.usesEventOrganization)
	#expect(project.dateStarted == nil)
}

@Test func expenseReportLineValues() async throws {
	let line = DolibarrExpenseReportLine(
		quantity: "2",
		unitPriceInclTax: "120.00",
		date: 1700000000,
		feeTypeId: "1",
		feeTypeCode: "TF_LUNCH",
		feeTypeLabel: "Lunch",
		totalExclTax: "200.00",
		totalTax: "40.00",
		totalInclTax: "240.00",
		taxRate: "20.000"
	)
	#expect(line.taxRateFraction == 0.2)
	#expect(line.unitPriceInclTaxValue == 120)
	#expect(abs(line.unitPriceExclTaxValue - 100) < 0.000001)
	#expect(line.quantityValue == 2)
	#expect(line.totalExclTaxValue == 200)
	#expect(line.totalInclTaxValue == 240)
}

@Test func productSupplierPriceValues() async throws {
	let price = DolibarrProductSupplierPrice(supplierPrice: "50.5", supplierUnitPrice: "10.10", supplierDiscountRate: "5", supplierTaxRate: "")
	#expect(price.supplierPriceValue == 50.5)
	#expect(price.supplierUnitPriceValue == 10.1)
	#expect(price.supplierDiscountFraction == 0.05)
	#expect(price.supplierTaxFraction == 0)
}

@Test func decodeProductSupplierPriceWithAllFields() async throws {
	let json = """
	{
		"id": "12",
		"product_fourn_price_id": "34",
		"fourn_ref": "SUP-12",
		"desc_supplier": "Box of 10",
		"fourn_id": "7",
		"fourn_name": "Acme",
		"fourn_qty": "10",
		"fourn_price": "90.00000000",
		"fourn_unitprice": "9.00000000",
		"fourn_remise_percent": "5",
		"fourn_remise": "4.50000000",
		"fourn_charges": "1.20000000",
		"fourn_tva_tx": "20.000",
		"fourn_tva_npr": "0",
		"fourn_multicurrency_code": "USD",
		"fourn_multicurrency_price": "99.00000000",
		"fourn_multicurrency_unitprice": "9.90000000",
		"fourn_multicurrency_tx": "1.10000000",
		"fk_availability": "2",
		"delivery_time_days": "3",
		"supplier_reputation": "FAVORITE",
		"supplier_barcode": "3700000000001",
		"supplier_fk_barcode_type": "2",
		"packaging": 5.0,
		"status": "1",
		"fourn_date_creation": 1700000000,
		"fourn_date_modification": 1700100000,
		"price_base_type": null
	}
	"""
	let price = try JSONDecoder().decode(DolibarrProductSupplierPrice.self, from: Data(json.utf8))

	#expect(price.id == "34")
	#expect(price.productId == "12")
	#expect(price.supplierDescription == "Box of 10")
	#expect(price.supplierMinimumQuantity == "10")
	#expect(price.supplierMinimumQuantityValue == 10)
	#expect(price.supplierDiscountAmountValue == 4.5)
	#expect(price.supplierChargesValue == 1.2)
	#expect(!price.isSupplierTaxNPR)
	#expect(price.supplierMulticurrencyCode == "USD")
	#expect(price.supplierMulticurrencyPriceValue == 99)
	#expect(price.supplierMulticurrencyUnitPriceValue == 9.9)
	#expect(price.supplierMulticurrencyRateValue == 1.1)
	#expect(price.supplierPriceBaseType == nil)
	#expect(price.supplierProductAvailability == "2")
	#expect(price.deliveryTimeDaysValue == 3)
	#expect(price.supplierReputation == "FAVORITE")
	#expect(price.supplierReputationValue == .favorite)
	#expect(price.supplierBarcode == "3700000000001")
	#expect(price.supplierBarcodeTypeId == "2")
	#expect(price.packagingValue == 5)
	#expect(price.isActive == true)
	#expect(price.dateCreated == Date(timeIntervalSince1970: 1700000000))
	#expect(price.dateModified == Date(timeIntervalSince1970: 1700100000))
}

@Test func decodeProductSupplierPriceFromOldServer() async throws {
	// Older servers, and servers without the barcode module or charges setting, omit or null these keys
	let json = """
	{
		"id": "12",
		"product_fourn_price_id": "34",
		"fourn_ref": "SUP-12",
		"fourn_id": "7",
		"fourn_name": "Acme",
		"fourn_qty": "1",
		"fourn_price": "9.00000000",
		"fourn_unitprice": "9.00000000",
		"fourn_remise_percent": "0",
		"fourn_tva_tx": "20.000",
		"fk_availability": null,
		"delivery_time_days": null,
		"supplier_reputation": "",
		"fourn_multicurrency_price": null,
		"fourn_date_creation": ""
	}
	"""
	let price = try JSONDecoder().decode(DolibarrProductSupplierPrice.self, from: Data(json.utf8))

	#expect(price.supplierDescription == nil)
	#expect(price.supplierDiscountAmount == nil)
	#expect(price.supplierCharges == nil)
	#expect(price.supplierTaxNPR == nil)
	#expect(price.supplierMulticurrencyPrice == nil)
	#expect(price.supplierProductAvailability == nil)
	#expect(price.deliveryTimeDays == nil)
	#expect(price.supplierReputation == nil)
	#expect(price.supplierReputationValue == nil)
	#expect(price.supplierBarcode == nil)
	#expect(price.packaging == nil)
	#expect(price.isActive == nil)
	#expect(price.dateCreated == nil)
	#expect(price.dateModified == nil)
}

@Test func productSupplierPriceReputationAndNPRSetters() async throws {
	let price = DolibarrProductSupplierPrice(supplierReputation: "UNKNOWN")
	#expect(price.supplierReputationValue == nil)
	price.supplierReputationValue = .doNotOrder
	#expect(price.supplierReputation == "DONOTORDER")
	price.supplierReputationValue = nil
	#expect(price.supplierReputation == nil)

	price.supplierTaxNPR = "3"
	#expect(price.isSupplierTaxNPR)
	price.isSupplierTaxNPR = false
	#expect(price.supplierTaxNPR == "0")
}

@Test func encodeProductSupplierPriceBody() async throws {
	let price = DolibarrProductSupplierPrice(
		id: "34",
		productId: "12",
		supplierProductRef: "SUP-12",
		supplierDescription: "Box of 10",
		supplierId: "7",
		supplierName: "Acme",
		supplierMinimumQuantity: "10",
		supplierPrice: "90",
		supplierUnitPrice: "9",
		supplierDiscountRate: "5",
		supplierDiscountAmount: "4.5",
		supplierTaxRate: "20",
		supplierTaxNPR: "1",
		supplierMulticurrencyCode: "USD",
		supplierMulticurrencyPrice: "99",
		supplierMulticurrencyRate: "1.1",
		supplierProductAvailability: "2",
		deliveryTimeDays: "3",
		supplierReputation: "FAVORITE",
		supplierBarcode: "3700000000001",
		supplierBarcodeTypeId: "2",
		packaging: "5",
		supplierPriceStatus: "1"
	)
	let data = try JSONEncoder().encode(price)
	let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])

	#expect(body["qty"] as? String == "10")
	#expect(body["buyprice"] as? String == "90")
	#expect(body["price_base_type"] as? String == "HT")
	#expect(body["fourn_id"] as? String == "7")
	#expect(body["availability"] as? String == "2")
	#expect(body["ref_fourn"] as? String == "SUP-12")
	#expect(body["tva_tx"] as? String == "20")
	#expect(body["charges"] as? String == "0")
	#expect(body["remise_percent"] as? String == "5")
	#expect(body["remise"] as? String == "4.5")
	#expect(body["newnpr"] as? Int == 1)
	#expect(body["delivery_time_days"] as? String == "3")
	#expect(body["supplier_reputation"] as? String == "FAVORITE")
	#expect(body["multicurrency_buyprice"] as? String == "99")
	#expect(body["multicurrency_price_base_type"] as? String == "HT")
	#expect(body["multicurrency_tx"] as? String == "1.1")
	#expect(body["multicurrency_code"] as? String == "USD")
	#expect(body["desc_fourn"] as? String == "Box of 10")
	#expect(body["barcode"] as? String == "3700000000001")
	#expect(body["fk_barcode_type"] as? String == "2")
	// Read-only and path values are not sent
	for key in ["id", "product_fourn_price_id", "fourn_name", "fourn_unitprice", "packaging", "status", "fourn_multicurrency_code"] {
		#expect(body[key] == nil, "\(key) should not be encoded")
	}
}

@Test func encodeProductSupplierPriceDefaults() async throws {
	let price = DolibarrProductSupplierPrice(supplierProductRef: "SUP-12", supplierId: "7", supplierMinimumQuantity: "1", supplierPrice: "9", supplierDiscountRate: "0", supplierTaxRate: "20")
	let data = try JSONEncoder().encode(price)
	let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])

	#expect(body["availability"] as? String == "0")
	#expect(body["remise"] as? String == "0")
	#expect(body["newnpr"] as? Int == 0)
	// Sent as null so Dolibarr clears it rather than storing 0
	#expect(body.keys.contains("delivery_time_days"))
	#expect(body["delivery_time_days"] is NSNull)
	#expect(body["supplier_reputation"] as? String == "")
	// Without a multicurrency price, the price is sent at rate 1 so multicurrency servers keep it
	#expect(body["multicurrency_buyprice"] as? String == "9")
	#expect(body["multicurrency_tx"] as? String == "1")
	#expect(body["multicurrency_code"] == nil)
	#expect(body["desc_fourn"] as? String == "")
	#expect(body["fk_barcode_type"] == nil)
}

@Test func projectAmountValues() async throws {
	let project = DolibarrProject(leadAmount: "1500.00000000", budgetAmount: nil)
	#expect(project.leadAmountValue == 1500)
	#expect(project.budgetAmountValue == 0)
}

@Test func taskWorkloadAndBillable() async throws {
	let task = DolibarrTask(billable: "1", plannedWorkload: "5400")
	#expect(task.isBillable)
	#expect(task.plannedWorkloadDuration == .seconds(5400))
	let emptyTask = DolibarrTask()
	#expect(!emptyTask.isBillable)
	#expect(emptyTask.plannedWorkloadDuration == nil)
}

// MARK: - Audit fields

@Test func decodeAuditFieldsFromStandardKeys() async throws {
	let json = """
	{
		"id": "1",
		"date_creation": 1700000000,
		"datec": 1600000000,
		"date_modification": "1700000100",
		"tms": 1600000100,
		"date_validation": 1700000200,
		"user_creation_id": "3",
		"user_author_id": "9",
		"user_modification_id": 5,
		"user_validation_id": "4"
	}
	"""
	let object = try JSONDecoder().decode(CommonBusinessObject.self, from: Data(json.utf8))
	#expect(object.dateCreated == Date(timeIntervalSince1970: 1700000000))
	#expect(object.dateModified == Date(timeIntervalSince1970: 1700000100))
	#expect(object.dateValidated == Date(timeIntervalSince1970: 1700000200))
	#expect(object.createdByUserId == "3")
	#expect(object.modifiedByUserId == "5")
	#expect(object.validatedByUserId == "4")
}

@Test func decodeAuditFieldsFromLegacyKeys() async throws {
	let json = """
	{
		"id": "1",
		"date_creation": null,
		"datec": 1600000000,
		"date_modification": "",
		"tms": 1600000100,
		"date_validation": null,
		"date_valid": "1600000200",
		"user_creation_id": null,
		"user_author_id": "",
		"fk_user_author": "0",
		"fk_user_creat": "7",
		"fk_user_modif": "8",
		"user_validation_id": null,
		"fk_user_valid": 6
	}
	"""
	let object = try JSONDecoder().decode(CommonBusinessObject.self, from: Data(json.utf8))
	#expect(object.dateCreated == Date(timeIntervalSince1970: 1600000000))
	#expect(object.dateModified == Date(timeIntervalSince1970: 1600000100))
	#expect(object.dateValidated == Date(timeIntervalSince1970: 1600000200))
	#expect(object.createdByUserId == "7")
	#expect(object.modifiedByUserId == "8")
	#expect(object.validatedByUserId == "6")
}

@Test func decodeAuditFieldsFromProjectKeys() async throws {
	let json = """
	{ "id": "1", "date_c": 1600000000, "date_m": 1600000100, "tms": 1500000000 }
	"""
	let object = try JSONDecoder().decode(CommonBusinessObject.self, from: Data(json.utf8))
	#expect(object.dateCreated == Date(timeIntervalSince1970: 1600000000))
	#expect(object.dateModified == Date(timeIntervalSince1970: 1600000100))
}

@Test func decodeAuditFieldsWhenMissingNullOrMalformed() async throws {
	let json = """
	{
		"id": "1",
		"date_creation": 0,
		"date_modification": null,
		"date_validation": "",
		"user_creation_id": "0",
		"user_modification_id": "",
		"user_valid": { "id": "1" },
		"user_validation_id": null
	}
	"""
	let object = try JSONDecoder().decode(CommonBusinessObject.self, from: Data(json.utf8))
	#expect(object.dateCreated == nil)
	#expect(object.dateModified == nil)
	#expect(object.dateValidated == nil)
	#expect(object.createdByUserId == nil)
	#expect(object.modifiedByUserId == nil)
	#expect(object.validatedByUserId == nil)
}

@Test func auditFieldsAreNotEncodedNorCompared() async throws {
	let json = """
	{ "id": "1", "date_creation": 1700000000, "user_creation_id": "3", "tms": 1700000100 }
	"""
	let object = try JSONDecoder().decode(CommonBusinessObject.self, from: Data(json.utf8))
	let encoded = try #require(String(data: JSONEncoder().encode(object), encoding: .utf8))
	#expect(!encoded.contains("date_creation"))
	#expect(!encoded.contains("user_creation_id"))
	#expect(!encoded.contains("tms"))
	let copy = CommonBusinessObject(copying: object)
	#expect(copy.dateCreated == object.dateCreated)
	#expect(copy.createdByUserId == "3")
	copy.creationUserId = "9"
	#expect(copy == object)
}

@Test func subclassAuditFieldsFallBackToObjectSpecificFields() async throws {
	let order = DolibarrOrder(dateCreation: 1700000000, userAuthorId: "3")
	#expect(order.dateCreated == Date(timeIntervalSince1970: 1700000000))
	#expect(order.createdByUserId == "3")
	let expenseReport = DolibarrExpenseReport(dateModify: 1700000100, userModifyId: "5")
	#expect(expenseReport.dateModified == Date(timeIntervalSince1970: 1700000100))
	#expect(expenseReport.modifiedByUserId == "5")
}

// MARK: - Task time spent

/// `lines` entry of `GET /tasks/1?includetimespent=2` on Dolibarr v25
@Test func decodeTaskTimeSpentListShape() async throws {
    let json = """
    {
        "socid": null,
        "thirdparty_name": null,
        "thirdparty_email": null,
        "project_ref": "PJ2602-0001",
        "project_label": "P1",
        "project_public": "0",
        "public": "0",
        "fk_task": "1",
        "task_ref": "TK2602-0001",
        "task_label": "T1",
        "timespent_line_id": "1",
        "timespent_line_ref_ext": null,
        "timespent_line_date": 1794610800,
        "timespent_line_datehour": 1794654000,
        "timespent_line_withhour": "0",
        "timespent_line_duration": "5400",
        "timespent_line_fk_user": "1",
        "timespent_line_fk_product": "0",
        "timespent_line_thm": null,
        "timespent_line_note": "task note text"
    }
    """
    let decoder = JSONDecoder()
    let timeSpent = try decoder.decode(DolibarrTaskTimeSpent.self, from: Data(json.utf8))

    #expect(timeSpent.id == "1")
    #expect(timeSpent.taskId == "1")
    #expect(timeSpent.dateTimestamp == 1794610800)
    #expect(timeSpent.dateHourTimestamp == 1794654000)
    #expect(timeSpent.withHour == false)
    #expect(timeSpent.date == Date(timeIntervalSince1970: 1794610800))
    #expect(timeSpent.durationSeconds == 5400)
    #expect(timeSpent.duration == .seconds(5400))
    #expect(timeSpent.userId == "1")
    #expect(timeSpent.productId == "0")
    #expect(timeSpent.hourlyRate == nil)
    #expect(timeSpent.note == "task note text")
}

@Test func taskTimeSpentDateUsesHourOnlyWhenSet() async throws {
    let timeSpent = DolibarrTaskTimeSpent(id: "1", dateTimestamp: 1794610800, dateHourTimestamp: 1794654000, withHour: true)
    #expect(timeSpent.date == Date(timeIntervalSince1970: 1794654000))
    timeSpent.withHour = false
    #expect(timeSpent.date == Date(timeIntervalSince1970: 1794610800))
}

@Test func taskTimeSpentDateSetterSetsHour() async throws {
    let timeSpent = DolibarrTaskTimeSpent(id: "1", dateTimestamp: 1794610800, dateHourTimestamp: 1794654000, withHour: false)
    timeSpent.date = Date(timeIntervalSince1970: 1794660000)
    #expect(timeSpent.withHour)
    #expect(timeSpent.dateHourTimestamp == 1794660000)
    #expect(timeSpent.date == Date(timeIntervalSince1970: 1794660000))
}

@Test func encodeTaskTimeSpentWriteBody() async throws {
    // 2026-11-14 11:00:00 GMT
    let timeSpent = DolibarrTaskTimeSpent(
        id: "1",
        taskId: "1",
        durationSeconds: 5400,
        userId: "3",
        productId: "7",
        note: "Meeting",
        progress: 150
    )
    timeSpent.date = Date(timeIntervalSince1970: 1794654000)

    let data = try JSONEncoder().encode(timeSpent)
    let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    #expect(Set(object.keys) == ["date", "duration", "user_id", "product_id", "note", "progress"])
    #expect(object["date"] as? String == "2026-11-14 11:00:00")
    #expect(object["duration"] as? Int == 5400)
    #expect(object["user_id"] as? Int == 3)
    #expect(object["product_id"] as? Int == 7)
    #expect(object["note"] as? String == "Meeting")
    #expect(object["progress"] as? Int == 100)
}

@Test func encodeNewTaskTimeSpentDefaults() async throws {
    let timeSpent = DolibarrTaskTimeSpent(durationSeconds: 60, productId: "0")
    timeSpent.date = Date(timeIntervalSince1970: 0)

    let data = try JSONEncoder().encode(timeSpent)
    let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    #expect(object["date"] as? String == "1970-01-01 00:00:00")
    #expect(object["user_id"] as? Int == 0)
    #expect(object["note"] as? String == "")
    #expect(object["product_id"] == nil)
    #expect(object["progress"] == nil)
}

@Test func encodeTaskTimeSpentWithoutDateFails() async throws {
    #expect(throws: EncodingError.self) {
        try JSONEncoder().encode(DolibarrTaskTimeSpent(durationSeconds: 60))
    }
}

/// Dolibarr v20 can return an order's `date` and `date_creation` as strings
@Test func decodeOrderDatesFromStrings() async throws {
	let json = """
	{
	  "id": "180",
	  "ref": "CO2411-0180",
	  "socid": "2",
	  "statut": "1",
	  "lines": [],
	  "total_ht": "0",
	  "total_tva": "0",
	  "total_ttc": "0",
	  "date_creation": "1743773588",
	  "date": "1743717600",
	  "date_validation": "",
	  "delivery_date": ""
	}
	"""
	let order = try JSONDecoder().decode(DolibarrOrder.self, from: Data(json.utf8))

	#expect(order.dateCreation == 1743773588)
	#expect(order.dateOrder == 1743717600)
	#expect(order.dateOrdered == Date(timeIntervalSince1970: 1743717600))
	#expect(order.dateValidation == nil)
}

/// `GET /orders/{id}` fields set by `Commande::fetch` on Dolibarr develop
@Test func decodeOrderPaymentDeliveryAndMulticurrencyDetails() async throws {
	let json = """
	{
	  "id": "12",
	  "ref": "CO2512-0012",
	  "ref_ext": "SHOP-1042",
	  "socid": "2",
	  "status": "1",
	  "lines": [],
	  "total_ht": "100.00000000",
	  "total_tva": "20.00000000",
	  "total_localtax1": "1.50000000",
	  "total_localtax2": "0.00000000",
	  "total_ttc": "121.50000000",
	  "source": "3",
	  "billed": 1,
	  "signed_status": 9,
	  "mode_reglement_id": "4",
	  "mode_reglement_code": "VIR",
	  "cond_reglement_id": "8",
	  "cond_reglement_code": "PT_DELIVERY",
	  "deposit_percent": 30,
	  "fk_account": "1",
	  "availability_id": "2",
	  "availability_code": "AV_1W",
	  "demand_reason_id": "1",
	  "demand_reason_code": "SRC_INTE",
	  "warehouse_id": 5,
	  "fk_incoterms": "3",
	  "location_incoterms": "Le Havre",
	  "label_incoterms": "FOB",
	  "module_source": "takepos",
	  "pos_source": "1",
	  "multicurrency_code": "USD",
	  "multicurrency_tx": "1.08000000",
	  "multicurrency_total_ht": "108.00000000",
	  "multicurrency_total_tva": "21.60000000",
	  "multicurrency_total_ttc": "131.22000000"
	}
	"""
	let decoder = JSONDecoder()
	let order = try decoder.decode(DolibarrOrder.self, from: Data(json.utf8))

	#expect(order.refExt == "SHOP-1042")
	#expect(order.orderMethodId == "3")
	#expect(order.billed == "1")
	#expect(order.signedStatusCode == "9")
	#expect(order.totalLocalTax1 == "1.50000000")
	#expect(order.totalLocalTax2 == "0.00000000")
	#expect(order.paymentMethodCode == "VIR")
	#expect(order.paymentTermsCode == "PT_DELIVERY")
	#expect(order.depositPercent == "30")
	#expect(order.bankAccountId == "1")
	#expect(order.availabilityCode == "AV_1W")
	#expect(order.sourceReasonCode == "SRC_INTE")
	#expect(order.warehouseId == "5")
	#expect(order.deliveryAddressId == nil)
	#expect(order.incotermsId == "3")
	#expect(order.incotermsLocation == "Le Havre")
	#expect(order.incotermsLabel == "FOB")
	#expect(order.moduleSource == "takepos")
	#expect(order.posSource == "1")
	#expect(order.multicurrencyRate == "1.08000000")
	#expect(order.multicurrencyTotalExclTax == "108.00000000")
	#expect(order.multicurrencyTotalTax == "21.60000000")
	#expect(order.multicurrencyTotalInclTax == "131.22000000")
	#expect(order.depositPercentValue == 30)
	#expect(order.totalLocalTax1Value == 1.5)
	#expect(order.multicurrencyRateValue == 1.08)
	#expect(order.multicurrencyTotalExclTaxValue == 108)
	#expect(order.multicurrencyTotalTaxValue == 21.6)
	#expect(order.multicurrencyTotalInclTaxValue == 131.22)

	let data = try JSONEncoder().encode(order)
	let body = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
	#expect(body["ref_ext"] as? String == "SHOP-1042")
	#expect(body["source"] as? String == "3")
	#expect(body["deposit_percent"] as? String == "30")
	#expect(body["fk_account"] as? String == "1")
	#expect(body["warehouse_id"] as? String == "5")
	#expect(body["fk_incoterms"] as? String == "3")
	#expect(body["location_incoterms"] as? String == "Le Havre")
	#expect(body["multicurrency_tx"] as? String == "1.08000000")
	#expect(body["fk_delivery_address"] == nil)

	// Read-only fields are never encoded
	for key in [
		"billed", "signed_status", "total_localtax1", "total_localtax2", "mode_reglement_code", "cond_reglement_code",
		"availability_code", "demand_reason_code", "label_incoterms",
		"multicurrency_total_ht", "multicurrency_total_tva", "multicurrency_total_ttc"
	] {
		#expect(body[key] == nil, "\(key) should not be encoded")
	}

	let redecoded = try decoder.decode(DolibarrOrder.self, from: data)
	#expect(keepingReadOnlyFields(of: order, in: redecoded) == order)
}

/// Dolibarr returns unset order dates as `0`, `"0"`, `""` or `null`: they decode as `nil`, not as 1970
@Test func orderDecodesZeroOrEmptyDatesAsNil() async throws {
	let json = """
	{
	  "id": "13",
	  "ref": "(PROV13)",
	  "socid": 2,
	  "status": 0,
	  "lines": [],
	  "total_ht": 0,
	  "total_tva": 0,
	  "total_ttc": 0,
	  "date_creation": 1743773588,
	  "date": 0,
	  "date_validation": null,
	  "delivery_date": "0",
	  "multicurrency_tx": "",
	  "multicurrency_total_ht": null,
	  "deposit_percent": "",
	  "location_incoterms": ""
	}
	"""
	let order = try JSONDecoder().decode(DolibarrOrder.self, from: Data(json.utf8))

	#expect(order.dateCreation == 1743773588)
	#expect(order.dateOrder == nil)
	#expect(order.dateOrdered == nil)
	#expect(order.dateValidation == nil)
	#expect(order.dateValidated == nil)
	#expect(order.deliveryDate == nil)
	#expect(order.dateDelivery == nil)
	#expect(order.multicurrencyRate == nil)
	#expect(order.multicurrencyRateValue == nil)
	#expect(order.multicurrencyTotalExclTax == nil)
	#expect(order.depositPercent == nil)
	#expect(order.incotermsLocation == nil)

	let redecoded = try JSONDecoder().decode(DolibarrOrder.self, from: JSONEncoder().encode(order))
	#expect(keepingStatus(of: order, in: redecoded) == order)
}

@Test func orderCopyKeepsPaymentDeliveryAndMulticurrencyDetails() async throws {
	let order = DolibarrOrder(
		refExt: "SHOP-1042",
		orderMethodId: "3",
		depositPercent: "30",
		bankAccountId: "1",
		warehouseId: "5",
		deliveryAddressId: "14",
		incotermsId: "3",
		incotermsLocation: "Le Havre",
		multicurrencyRate: "1.08",
		thirdPartyId: "2",
		id: "12"
	)
	let copy = DolibarrOrder(copying: order)
	#expect(copy == order)
	#expect(copy.hashValue == order.hashValue)

	copy.warehouseId = "6"
	#expect(copy != order)

	let target = DolibarrOrder()
	target.copy(order)
	#expect(target == order)
}

// MARK: - Payments

/// `GET /invoices/{id}/payments` response on Dolibarr v21+: a payment and a credit note used on the invoice
@Test func decodeInvoicePaymentEntries() async throws {
    let json = """
    [
        { "amount": "50.00000000", "type": "CHQ", "typeline": "payment", "date": "2026-11-20 12:00:00", "num": "0001234", "ref": "PAY2611-0001", "ref_ext": "", "fk_bank_line": "12" },
        { "amount": "20.00000000", "type": "(CREDIT_NOTE)", "typeline": "discount", "date": "2026-11-21 09:30:00", "num": "", "ref": "AV2611-0001" }
    ]
    """
    let payments = try JSONDecoder().decode([DolibarrPayment].self, from: Data(json.utf8))

    #expect(payments.count == 2)
    let payment = payments[0]
    #expect(payment.id == "payment-PAY2611-0001")
    #expect(payment.ref == "PAY2611-0001")
    #expect(payment.refExt == nil)
    #expect(payment.lineType == .payment)
    #expect(!payment.isDiscount)
    // 2026-11-20 12:00:00 GMT
    #expect(payment.dateTimestamp == 1795176000)
    #expect(payment.date == Date(timeIntervalSince1970: 1795176000))
    #expect(payment.amount == "50.00000000")
    #expect(payment.amountValue == 50)
    #expect(payment.typeCode == "CHQ")
    #expect(payment.number == "0001234")
    #expect(payment.bankLineId == "12")
    #expect(payment.accountId == nil)

    let creditNote = payments[1]
    #expect(creditNote.id == "discount-AV2611-0001")
    #expect(creditNote.isDiscount)
    #expect(creditNote.typeCode == "(CREDIT_NOTE)")
    #expect(creditNote.number == nil)
    #expect(creditNote.bankLineId == nil)
}

/// `GET /supplierinvoices/{id}/payments` on Dolibarr v20: no `typeline`, numbers as numbers
@Test func decodeSupplierInvoicePaymentEntryWithoutLineType() async throws {
    let json = """
    { "amount": 120.5, "type": "VIR", "date": "2026-11-02", "num": null, "ref": "SPAY2611-0003", "fk_bank_line": 0 }
    """
    let payment = try JSONDecoder().decode(DolibarrPayment.self, from: Data(json.utf8))

    #expect(payment.id == "payment-SPAY2611-0003")
    #expect(payment.lineType == nil)
    #expect(!payment.isDiscount)
    // 2026-11-02 00:00:00 GMT
    #expect(payment.dateTimestamp == 1793577600)
    #expect(payment.amountValue == 120.5)
    #expect(payment.typeCode == "VIR")
    #expect(payment.number == nil)
    #expect(payment.bankLineId == nil)
}

/// `GET /paiements/{id}` response on Dolibarr v23+, trimmed to mapped and representative keys
@Test func decodeClientPayment() async throws {
    let json = """
    {
        "id": "7",
        "ref": "PAY2611-0001",
        "ref_ext": null,
        "date": 1795176000,
        "datepaye": 1795176000,
        "amount": "50.00000000",
        "montant": "50.00000000",
        "multicurrency_amount": "50.00000000",
        "num_payment": "0001234",
        "note_private": "Paid at the counter",
        "type_label": "Cheque",
        "type_code": "CHQ",
        "statut": "0",
        "ext_payment_id": null,
        "ext_payment_site": null,
        "bank_account": "1",
        "fk_account": "1",
        "bank_line": "12",
        "paiementid": null,
        "array_options": []
    }
    """
    let payment = try JSONDecoder().decode(DolibarrPayment.self, from: Data(json.utf8))

    #expect(payment.id == "7")
    #expect(payment.ref == "PAY2611-0001")
    #expect(payment.refExt == nil)
    #expect(payment.dateTimestamp == 1795176000)
    #expect(payment.amountValue == 50)
    #expect(payment.multicurrencyAmountValue == 50)
    #expect(payment.number == "0001234")
    #expect(payment.notePrivate == "Paid at the counter")
    #expect(payment.typeCode == "CHQ")
    #expect(payment.typeLabel == "Cheque")
    #expect(payment.status == "0")
    #expect(payment.accountId == "1")
    #expect(payment.bankLineId == "12")
    #expect(payment.externalPaymentId == nil)
    #expect(payment.lineType == nil)
}

@Test func encodeClientInvoicePaymentBody() async throws {
    let payment = DolibarrPayment(
        dateTimestamp: 1795176000,
        amount: "49.99",
        number: "0001234",
        notePrivate: "Paid at the counter",
        accountId: "1",
        invoiceId: "42",
        invoiceKind: .invoice,
        paymentTypeId: "7",
        closePaidInvoices: true,
        chequeIssuer: "John Doe",
        chequeBank: "Bank"
    )

    let data = try JSONEncoder().encode(payment)
    let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    #expect(Set(object.keys) == ["arrayofamounts", "datepaye", "paymentid", "closepaidinvoices", "accountid", "num_payment", "comment", "chqemetteur", "chqbank", "accepthigherpayment"])
    let amounts = try #require(object["arrayofamounts"] as? [String: [String: String]])
    #expect(amounts == ["42": ["amount": "49.99", "multicurrency_amount": ""]])
    #expect(object["datepaye"] as? String == "1795176000")
    #expect(object["paymentid"] as? Int == 7)
    #expect(object["closepaidinvoices"] as? String == "yes")
    #expect(object["accountid"] as? Int == 1)
    #expect(object["num_payment"] as? String == "0001234")
    #expect(object["comment"] as? String == "Paid at the counter")
    #expect(object["chqemetteur"] as? String == "John Doe")
    #expect(object["chqbank"] as? String == "Bank")
    #expect(object["accepthigherpayment"] as? Bool == false)
}

@Test func encodeSupplierInvoicePaymentBody() async throws {
    let payment = DolibarrPayment(
        refExt: "EXT-1",
        dateTimestamp: 1795176000,
        amount: "120.50",
        accountId: "2",
        invoiceId: "9",
        invoiceKind: .supplierInvoice,
        paymentTypeId: "2",
        acceptHigherPayment: true
    )

    let data = try JSONEncoder().encode(payment)
    let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    #expect(Set(object.keys) == ["amount", "datepaye", "payment_mode_id", "closepaidinvoices", "accountid"])
    #expect(object["amount"] as? Double == 120.5)
    #expect(object["datepaye"] as? Int == 1795176000)
    #expect(object["payment_mode_id"] as? Int == 2)
    #expect(object["closepaidinvoices"] as? String == "no")
    #expect(object["accountid"] as? Int == 2)
}

@Test func encodePaymentWithMissingFieldsFails() async throws {
    let complete = DolibarrPayment(dateTimestamp: 1795176000, amount: "10", accountId: "1", invoiceId: "42", paymentTypeId: "7")
    _ = try JSONEncoder().encode(complete)

    let invalid: [(DolibarrPayment) -> Void] = [
        { $0.invoiceId = "" },
        { $0.dateTimestamp = nil },
        { $0.amount = "" },
        { $0.amount = "0" },
        { $0.amount = "-5" },
        { $0.amount = "abc" },
        { $0.paymentTypeId = nil },
        { $0.paymentTypeId = "0" },
        { $0.accountId = nil },
        { $0.accountId = "0" }
    ]
    for change in invalid {
        let payment = DolibarrPayment(copying: complete)
        change(payment)
        #expect(throws: EncodingError.self) {
            try JSONEncoder().encode(payment)
        }
    }
}

@Test func paymentCopyIsEqualWithSameHash() async throws {
    let payment = DolibarrPayment(id: "7", ref: "PAY2611-0001", amount: "50", typeCode: "CHQ", accountId: "1")
    let copy = DolibarrPayment(copying: payment)
    #expect(copy == payment)
    #expect(copy.hashValue == payment.hashValue)

    copy.amount = "60"
    #expect(copy != payment)
    #expect(copy.hashValue != payment.hashValue)

    payment.copy(copy)
    #expect(copy == payment)
}

/// `GET /bankaccounts` entry on Dolibarr v24, trimmed to mapped and representative keys
@Test func decodeBankAccount() async throws {
    let json = """
    {
        "id": "1",
        "ref": "BANK1",
        "label": "Main account",
        "type": "1",
        "courant": "1",
        "bank": "My Bank",
        "clos": "0",
        "status": "0",
        "currency_code": "EUR",
        "iban": "FR7600000000000000000000000",
        "balance": 1520.35
    }
    """
    let account = try JSONDecoder().decode(DolibarrBankAccount.self, from: Data(json.utf8))

    #expect(account.id == "1")
    #expect(account.ref == "BANK1")
    #expect(account.label == "Main account")
    #expect(account.type == .current)
    #expect(!account.isClosed)
    #expect(account.currencyCode == "EUR")
    #expect(account.bank == "My Bank")
    #expect(account.balanceValue == 1520.35)

    let closedCash = try JSONDecoder().decode(DolibarrBankAccount.self, from: Data(#"{ "id": 3, "ref": "CASH", "label": "Till", "courant": 2, "clos": 1, "bank": "" }"#.utf8))
    #expect(closedCash.id == "3")
    #expect(closedCash.type == .cash)
    #expect(closedCash.isClosed)
    #expect(closedCash.bank == nil)
    #expect(closedCash.balance == nil)

    let redecoded = try JSONDecoder().decode(DolibarrBankAccount.self, from: JSONEncoder().encode(account))
    #expect(redecoded == account)
}

/// User permissions `banque` node, only returned with the Banque module
@Test func decodeBankUserPermissions() async throws {
    let json = """
    {
        "user": {
            "user": {"lire": 1},
            "self": {"creer": 1},
            "user_advance": {"readperms": 1},
            "self_advance": {"readperms": 1},
            "group_advance": {"read": 1}
        },
        "facture": {
            "lire": 1,
            "paiement": 1
        },
        "banque": {
            "lire": 1,
            "modifier": 1,
            "cheque": 1
        }
    }
    """
    let decoder = JSONDecoder()
    let permissions = try decoder.decode(DolibarrUserPermissions.self, from: Data(json.utf8))
    let bank = try #require(permissions.bank)

    #expect(bank.read == 1)
    #expect(bank.modify == 1)
    #expect(bank.configure == nil)
    #expect(bank.cheque == 1)
    #expect(permissions.facture?.paiement == 1)

    let redecoded = try decoder.decode(DolibarrUserPermissions.self, from: JSONEncoder().encode(permissions))
    #expect(redecoded == permissions)
}

@Test func bankUserPermissionsHelpers() async throws {
    let permissions = DolibarrUserPermissionsBank(read: 1, modify: 1, configure: nil, consolidate: 1, transfer: 1)
    #expect(permissions.canReadBankAccounts)
    #expect(permissions.canModifyBankLines)
    #expect(!permissions.canTransfer)
    #expect(permissions.canReconcile)
    #expect(DolibarrUserPermissionsBank(configure: 1).canTransfer)
    #expect(!DolibarrUserPermissionsBank().canReadBankAccounts)
}

/// `GET /bankaccounts/{id}` on Dolibarr v24, with the account details
@Test func decodeBankAccountDetails() async throws {
    let json = """
    {
        "id": "2",
        "ref": "BANK2",
        "label": "Savings",
        "type": "0",
        "courant": "0",
        "bank": "My Bank",
        "clos": "0",
        "status": "0",
        "rappro": "1",
        "url": "https://bank.example",
        "code_banque": "30004",
        "code_guichet": "00001",
        "number": "00012345678",
        "cle_rib": "45",
        "bic": "BNPAFRPP",
        "iban": "FR7630004000010001234567845",
        "iban_prefix": "FR7630004000010001234567845",
        "owner_name": "M34D",
        "proprio": "M34D",
        "owner_address": "1 rue de la Paix",
        "owner_zip": "75001",
        "owner_town": "Paris",
        "owner_country_id": "1",
        "address": "2 avenue des Banques",
        "domiciliation": "2 avenue des Banques",
        "country_id": 1,
        "account_number": "512100",
        "fk_accountancy_journal": "4",
        "currency_code": "EUR",
        "min_allowed": "0.00000000",
        "min_desired": "1000.00000000",
        "comment": "<p>Reserve</p>",
        "balance": 0
    }
    """
    let account = try JSONDecoder().decode(DolibarrBankAccount.self, from: Data(json.utf8))

    #expect(account.type == .savings)
    #expect(!account.isCash)
    #expect(account.isReconcilable == true)
    #expect(account.url == "https://bank.example")
    #expect(account.bankCode == "30004")
    #expect(account.branchCode == "00001")
    #expect(account.number == "00012345678")
    #expect(account.ribKey == "45")
    #expect(account.bic == "BNPAFRPP")
    #expect(account.iban == "FR7630004000010001234567845")
    #expect(account.ownerName == "M34D")
    #expect(account.ownerAddress == "1 rue de la Paix")
    #expect(account.ownerZip == "75001")
    #expect(account.ownerTown == "Paris")
    #expect(account.ownerCountryId == "1")
    #expect(account.bankAddress == "2 avenue des Banques")
    #expect(account.countryId == "1")
    #expect(account.accountingAccount == "512100")
    #expect(account.accountancyJournalId == "4")
    #expect(account.minAllowedValue == 0)
    #expect(account.minDesiredValue == 1000)
    #expect(account.comment == "<p>Reserve</p>")
    // Up to v23, `GET /bankaccounts/{id}` returns the constructor's uncomputed 0
    #expect(account.balance == "0")

    let redecoded = try JSONDecoder().decode(DolibarrBankAccount.self, from: JSONEncoder().encode(account))
    #expect(redecoded == account)
    #expect(redecoded.hashValue == account.hashValue)

    let legacy = try JSONDecoder().decode(DolibarrBankAccount.self, from: Data(#"{ "id": 4, "label": "Till", "courant": 2, "rappro": 0, "iban_prefix": "FR76", "proprio": "Shop", "domiciliation": "Here", "country_id": 0, "number": "" }"#.utf8))
    #expect(legacy.isCash)
    #expect(legacy.isReconcilable == false)
    #expect(legacy.iban == "FR76")
    #expect(legacy.ownerName == "Shop")
    #expect(legacy.bankAddress == "Here")
    #expect(legacy.countryId == nil)
    #expect(legacy.number == nil)
    #expect(DolibarrBankAccount(id: "5").isReconcilable == nil)
}

@Test func bankAccountCopyIsEqualWithSameHash() async throws {
    let account = DolibarrBankAccount(id: "1", ref: "BANK1", label: "Main", typeCode: "1", iban: "FR76", isReconcilable: true, minAllowed: "-500")
    let copy = DolibarrBankAccount(copying: account)
    #expect(copy == account)
    #expect(copy.hashValue == account.hashValue)

    copy.iban = "FR77"
    #expect(copy != account)

    account.copy(copy)
    #expect(account == copy)
}

/// `GET /bankaccounts/{id}/lines` entries on Dolibarr v24, trimmed to mapped and representative keys
@Test func decodeBankAccountLines() async throws {
    let json = """
    [
        {
            "id": "12",
            "ref": "12",
            "datec": 1795176000,
            "dateo": 1795132800,
            "datev": 1795219200,
            "amount": "50.00000000",
            "amount_main_currency": null,
            "fk_user_author": "1",
            "fk_user_rappro": "2",
            "fk_type": "CHQ",
            "fk_bordereau": "3",
            "fk_account": "1",
            "bank_account_ref": "BANK1",
            "bank_account_label": "Main account",
            "numero_compte": null,
            "emetteur": "John Doe",
            "rappro": 1,
            "num_releve": "202611",
            "num_chq": "0001234",
            "bank_chq": "Other Bank",
            "label": "(CustomerInvoicePayment)",
            "note": "Counter",
            "user_rappro": null,
            "array_options": [],
            "entity": 1
        },
        {
            "id": 13,
            "ref": "",
            "datec": "1795262400",
            "dateo": "1795219200",
            "datev": "",
            "amount": -45.5,
            "amount_main_currency": "-49.10",
            "fk_user_author": null,
            "fk_user_rappro": null,
            "fk_type": "CB",
            "fk_bordereau": 0,
            "fk_account": 1,
            "emetteur": null,
            "rappro": "0",
            "num_releve": "",
            "num_chq": "",
            "bank_chq": null,
            "label": "Office supplies",
            "note": null
        }
    ]
    """
    let lines = try JSONDecoder().decode([DolibarrBankAccountLine].self, from: Data(json.utf8))
    #expect(lines.count == 2)

    let payment = lines[0]
    #expect(payment.id == "12")
    #expect(payment.ref == "12")
    #expect(payment.accountId == "1")
    #expect(payment.dateTimestamp == 1795132800)
    #expect(payment.valueDateTimestamp == 1795219200)
    #expect(payment.dateCreationTimestamp == 1795176000)
    #expect(payment.date == Date(timeIntervalSince1970: 1795132800))
    #expect(payment.typeCode == "CHQ")
    #expect(payment.label == "(CustomerInvoicePayment)")
    #expect(payment.amountValue == 50)
    #expect(payment.isCredit)
    #expect(payment.amountMainCurrency == nil)
    #expect(payment.chequeNumber == "0001234")
    #expect(payment.chequeIssuer == "John Doe")
    #expect(payment.chequeBank == "Other Bank")
    #expect(payment.statementNumber == "202611")
    #expect(payment.isReconciled)
    #expect(payment.chequeReceiptId == "3")
    #expect(payment.userAuthorId == "1")
    #expect(payment.userReconciledId == "2")
    #expect(payment.accountRef == "BANK1")
    #expect(payment.accountLabel == "Main account")
    #expect(payment.note == "Counter")
    #expect(payment.accountingCode == nil)

    let card = lines[1]
    #expect(card.id == "13")
    #expect(card.ref == "13")
    #expect(card.accountId == "1")
    #expect(card.dateTimestamp == 1795219200)
    #expect(card.valueDateTimestamp == nil)
    #expect(card.dateCreationTimestamp == 1795262400)
    #expect(card.amountValue == -45.5)
    #expect(!card.isCredit)
    #expect(card.amountMainCurrencyValue == -49.1)
    #expect(card.chequeNumber == nil)
    #expect(card.statementNumber == nil)
    #expect(!card.isReconciled)
    #expect(card.chequeReceiptId == nil)
    #expect(card.userAuthorId == nil)
    #expect(card.accountRef == nil)
}

@Test func encodeBankAccountLineBody() async throws {
    let line = DolibarrBankAccountLine(
        accountId: "1",
        dateTimestamp: 1795132800,
        valueDateTimestamp: 1795219200,
        typeCode: "CHQ",
        label: " Deposit ",
        amount: "120.50",
        chequeNumber: "0001234",
        chequeIssuer: "John Doe",
        chequeBank: "Other Bank",
        statementNumber: "202611",
        accountingCode: "706000",
        categoryId: "5"
    )

    let data = try JSONEncoder().encode(line)
    let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    #expect(Set(object.keys) == ["date", "type", "label", "amount", "category", "cheque_number", "cheque_writer", "cheque_bank", "accountancycode", "datev", "num_releve"])
    #expect(object["date"] as? Int == 1795132800)
    #expect(object["datev"] as? Int == 1795219200)
    #expect(object["type"] as? String == "CHQ")
    #expect(object["label"] as? String == "Deposit")
    #expect(object["amount"] as? Double == 120.5)
    #expect(object["category"] as? Int == 5)
    #expect(object["cheque_number"] as? String == "0001234")
    #expect(object["cheque_writer"] as? String == "John Doe")
    #expect(object["cheque_bank"] as? String == "Other Bank")
    #expect(object["accountancycode"] as? String == "706000")
    #expect(object["num_releve"] as? String == "202611")

    let withdrawal = DolibarrBankAccountLine(accountId: "3", dateTimestamp: 1795132800, typeCode: "LIQ", label: "Till", amount: "-20", chequeNumber: "", categoryId: "0")
    let minimal = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(withdrawal)) as? [String: Any])
    #expect(Set(minimal.keys) == ["date", "type", "label", "amount"])
    #expect(minimal["amount"] as? Double == -20)

    withdrawal.amount = "0"
    _ = try JSONEncoder().encode(withdrawal)
}

@Test func encodeBankAccountLineWithMissingFieldsFails() async throws {
    let complete = DolibarrBankAccountLine(accountId: "1", dateTimestamp: 1795132800, typeCode: "VIR", label: "Rent", amount: "-800")
    _ = try JSONEncoder().encode(complete)

    let invalid: [(DolibarrBankAccountLine) -> Void] = [
        { $0.dateTimestamp = nil },
        { $0.dateTimestamp = 0 },
        { $0.typeCode = nil },
        { $0.typeCode = " " },
        { $0.label = "" },
        { $0.label = " \n" },
        { $0.amount = "" },
        { $0.amount = "abc" }
    ]
    for change in invalid {
        let line = DolibarrBankAccountLine(copying: complete)
        change(line)
        #expect(throws: EncodingError.self) {
            try JSONEncoder().encode(line)
        }
    }
}

@Test func bankAccountLineCopyIsEqualWithSameHash() async throws {
    let line = DolibarrBankAccountLine(id: "12", accountId: "1", dateTimestamp: 1795132800, typeCode: "CB", label: "Fuel", amount: "-60", categoryId: "2", isReconciled: true)
    let copy = DolibarrBankAccountLine(copying: line)
    #expect(copy == line)
    #expect(copy.hashValue == line.hashValue)

    copy.amount = "-61"
    #expect(copy != line)

    line.copy(copy)
    #expect(line == copy)
}

@Test func encodeBankTransferBody() async throws {
    var transfer = DolibarrBankTransfer(fromAccountId: "1", toAccountId: "3", dateTimestamp: 1795132800, label: " Cash withdrawal ", amount: "200", chequeNumber: "T-1")

    let object = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(transfer)) as? [String: Any])
    #expect(Set(object.keys) == ["bankaccount_from_id", "bankaccount_to_id", "date", "description", "amount", "cheque_number"])
    #expect(object["bankaccount_from_id"] as? Int == 1)
    #expect(object["bankaccount_to_id"] as? Int == 3)
    #expect(object["date"] as? Int == 1795132800)
    #expect(object["description"] as? String == "Cash withdrawal")
    #expect(object["amount"] as? Double == 200)
    #expect(object["cheque_number"] as? String == "T-1")

    transfer.amountTo = "185.30"
    transfer.chequeNumber = nil
    let converted = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(transfer)) as? [String: Any])
    #expect(Set(converted.keys) == ["bankaccount_from_id", "bankaccount_to_id", "date", "description", "amount", "amount_to"])
    #expect(converted["amount_to"] as? Double == 185.3)

    transfer.date = Date(timeIntervalSince1970: 1795219200)
    #expect(transfer.dateTimestamp == 1795219200)
}

@Test func encodeBankTransferWithInvalidFieldsFails() async throws {
    let complete = DolibarrBankTransfer(fromAccountId: "1", toAccountId: "2", dateTimestamp: 1795132800, label: "Transfer", amount: "10")
    _ = try JSONEncoder().encode(complete)

    let invalid: [(inout DolibarrBankTransfer) -> Void] = [
        { $0.fromAccountId = "" },
        { $0.toAccountId = "0" },
        { $0.toAccountId = "1" },
        { $0.dateTimestamp = nil },
        { $0.label = " " },
        { $0.amount = "0" },
        { $0.amount = "-10" },
        { $0.amount = "abc" },
        { $0.amountTo = "-5" }
    ]
    for change in invalid {
        var transfer = complete
        change(&transfer)
        #expect(throws: EncodingError.self) {
            try JSONEncoder().encode(transfer)
        }
    }
}

/// `POST /bankaccounts/transfer` response
@Test func decodeBankTransferResult() async throws {
    let json = """
    {
        "success": {
            "code": 201,
            "message": "Internal wire transfer created successfully.",
            "bank_id_from": 41,
            "bank_id_to": "42"
        }
    }
    """
    let result = try JSONDecoder().decode(DolibarrBankTransferResult.self, from: Data(json.utf8))
    #expect(result == DolibarrBankTransferResult(fromLineId: "41", toLineId: "42", message: "Internal wire transfer created successfully."))
}

/// `GET /bankaccounts/{id}/lines/{line_id}/links`, with the numeric keys older Dolibarr versions add
@Test func decodeBankAccountLineLinks() async throws {
    let json = """
    [
        { "url": "/compta/paiement/card.php?id=", "url_id": "7", "label": "(paiement)", "type": "payment", "fk_bank": "12" },
        { "0": "/comm/card.php?socid=", "1": "4", "2": "ACME", "3": "company", "url": "/comm/card.php?socid=", "url_id": 4, "label": "ACME", "type": "company", "fk_bank": 12 },
        { "url": "", "url_id": "9", "label": "", "type": "custom_module", "fk_bank": null }
    ]
    """
    let links = try JSONDecoder().decode([DolibarrBankAccountLineLink].self, from: Data(json.utf8))
    #expect(links.count == 3)

    #expect(links[0].objectId == "7")
    #expect(links[0].type == .payment)
    #expect(links[0].url == "/compta/paiement/card.php?id=")
    #expect(links[0].lineId == "12")

    #expect(links[1].objectId == "4")
    #expect(links[1].type == .company)
    #expect(links[1].label == "ACME")
    #expect(links[1].lineId == "12")

    #expect(links[2].type == nil)
    #expect(links[2].typeCode == "custom_module")
    #expect(links[2].url == nil)
    #expect(links[2].lineId == nil)

    #expect(DolibarrBankAccountLineLink.LinkType(rawValue: "banktransfert") == .bankTransfer)
    #expect(DolibarrBankAccountLineLink.LinkType(rawValue: "direct-debit") == .directDebit)

    let redecoded = try JSONDecoder().decode([DolibarrBankAccountLineLink].self, from: JSONEncoder().encode(links))
    #expect(redecoded == links)
}

/// `GET /invoices/{id}` adds payment totals, which are never sent back
@Test func decodeInvoicePaymentTotals() async throws {
    let json = """
    {
        "id": "42",
        "ref": "FA2611-0042",
        "socid": "7",
        "statut": "1",
        "type": "0",
        "paye": "0",
        "date": 1795089600,
        "lines": [],
        "total_ht": "100.00000000",
        "total_tva": "20.00000000",
        "total_ttc": "120.00000000",
        "totalpaid": 50,
        "totalcreditnotes": 20.5,
        "totaldeposits": "0",
        "remaintopay": "49.5"
    }
    """
    let invoice = try JSONDecoder().decode(DolibarrInvoice.self, from: Data(json.utf8))

    #expect(invoice.totalPaidValue == 50)
    #expect(invoice.totalCreditNotesValue == 20.5)
    #expect(invoice.totalDepositsValue == 0)
    #expect(invoice.remainToPay == "49.5")
    #expect(invoice.remainToPayValue == 49.5)

    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(invoice)) as? [String: Any])
    #expect(body["totalpaid"] == nil)
    #expect(body["totalcreditnotes"] == nil)
    #expect(body["totaldeposits"] == nil)
    #expect(body["remaintopay"] == nil)

    let copy = DolibarrInvoice(copying: invoice)
    #expect(copy == invoice)
    copy.remainToPay = "0"
    #expect(copy != invoice)
    #expect(copy.hashValue != invoice.hashValue)
}

/// `GET /invoices/{id}` of a TakePOS credit note, on Dolibarr v23+
@Test func decodePointOfSaleInvoice() async throws {
    let json = """
    {
        "id": "43",
        "ref": "AV2611-0003",
        "socid": "1",
        "statut": "1",
        "type": "2",
        "paye": "0",
        "date": 1795089600,
        "date_lim_reglement": 1795089600,
        "fk_account": "2",
        "fk_facture_source": "42",
        "model_pdf": "sponge",
        "mode_reglement_id": "4",
        "cond_reglement_id": "1",
        "module_source": "takepos",
        "pos_source": "1",
        "pos_print_counter": 2,
        "lines": [],
        "total_ht": "-10.00000000",
        "total_tva": "-2.00000000",
        "total_ttc": "-12.00000000"
    }
    """
    let invoice = try JSONDecoder().decode(DolibarrInvoice.self, from: Data(json.utf8))

    #expect(invoice.type == .creditNote)
    #expect(invoice.dueDate == 1795089600)
    #expect(invoice.dateDue == Date(timeIntervalSince1970: 1795089600))
    #expect(invoice.bankAccountId == "2")
    #expect(invoice.sourceInvoiceId == "42")
    #expect(invoice.pdfModel == "sponge")
    #expect(invoice.moduleSource == "takepos")
    #expect(invoice.posSource == "1")
    #expect(invoice.posPrintCount == 2)
    #expect(invoice.isPointOfSale)

    let data = try JSONEncoder().encode(invoice)
    let body = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
    // Dolibarr v20+ computes the due date again from the payment terms on update
    #expect(body["date_lim_reglement"] == nil)
    #expect(body["fk_account"] as? String == "2")
    #expect(body["fk_facture_source"] as? String == "42")
    #expect(body["model_pdf"] as? String == "sponge")
    #expect(body["module_source"] as? String == "takepos")
    #expect(body["pos_source"] as? String == "1")
    #expect(body["pos_print_counter"] == nil)

    let redecoded = try JSONDecoder().decode(DolibarrInvoice.self, from: data)
    redecoded.posPrintCount = invoice.posPrintCount
    redecoded.dueDate = invoice.dueDate
    #expect(keepingStatus(of: invoice, in: redecoded) == invoice)

    let copy = DolibarrInvoice(copying: invoice)
    #expect(copy == invoice)
    copy.posSource = "2"
    #expect(copy != invoice)
    #expect(copy.hashValue != invoice.hashValue)
}

/// An invoice made on the invoice card has an empty point of sale and unset IDs and dates
@Test func decodeInvoiceNotMadeAtPointOfSale() async throws {
    let json = """
    {
        "id": "44",
        "ref": "(PROV44)",
        "socid": "7",
        "statut": "0",
        "type": "0",
        "paye": "0",
        "date": 1795089600,
        "date_lim_reglement": "",
        "fk_account": null,
        "fk_facture_source": "0",
        "module_source": "",
        "pos_source": null,
        "lines": [],
        "total_ht": "0.00000000",
        "total_tva": "0.00000000",
        "total_ttc": "0.00000000"
    }
    """
    let invoice = try JSONDecoder().decode(DolibarrInvoice.self, from: Data(json.utf8))

    #expect(invoice.dueDate == nil)
    #expect(invoice.dateDue == nil)
    #expect(invoice.bankAccountId == nil)
    #expect(invoice.sourceInvoiceId == nil)
    #expect(invoice.moduleSource == nil)
    #expect(invoice.posSource == nil)
    #expect(invoice.posPrintCount == nil)
    #expect(!invoice.isPointOfSale)

    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(invoice)) as? [String: Any])
    #expect(body["date_lim_reglement"] == nil)
    #expect(body["fk_account"] == nil)
    #expect(body["fk_facture_source"] == nil)
    #expect(body["module_source"] == nil)
    #expect(body["pos_source"] == nil)
}

/// Dolibarr returns invoice timestamps as numbers, numeric strings, `""`, `0` or `null`
@Test func decodeInvoiceTimestamps() async throws {
    func decode(date: String, dateValidation: String, dueDate: String) throws -> DolibarrInvoice {
        let json = """
        {
            "id": "45",
            "ref": "FA2611-0045",
            "socid": "7",
            "statut": "1",
            "type": "0",
            "paye": "0",
            "date": \(date),
            "date_validation": \(dateValidation),
            "date_lim_reglement": \(dueDate),
            "lines": [],
            "total_ht": "0",
            "total_tva": "0",
            "total_ttc": "0"
        }
        """
        return try JSONDecoder().decode(DolibarrInvoice.self, from: Data(json.utf8))
    }

    let strings = try decode(date: "\"1795089600\"", dateValidation: "\"1795093200\"", dueDate: "\"1797681600\"")
    #expect(strings.date == 1795089600)
    #expect(strings.dateInvoiced == Date(timeIntervalSince1970: 1795089600))
    #expect(strings.dateValidation == 1795093200)
    #expect(strings.dateValidated == Date(timeIntervalSince1970: 1795093200))
    #expect(strings.dueDate == 1797681600)

    let zeros = try decode(date: "0", dateValidation: "\"0\"", dueDate: "0")
    #expect(zeros.date == 0)
    #expect(zeros.dateValidation == nil)
    #expect(zeros.dueDate == nil)
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(zeros)) as? [String: Any])
    #expect(body["date"] == nil)
    #expect(body["date_validation"] == nil)

    let unset = try decode(date: "null", dateValidation: "\"\"", dueDate: "null")
    #expect(unset.date == 0)
    #expect(unset.dateValidation == nil)
    #expect(unset.dueDate == nil)
}

/// The due date is only sent when creating an invoice
@Test func encodeNewInvoiceDueDate() async throws {
    let invoice = DolibarrInvoice(date: 1795089600, dueDate: 1797681600, paymentTermsId: "1", thirdPartyId: "7")
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(invoice)) as? [String: Any])
    #expect(body["date_lim_reglement"] as? Int == 1797681600)
    #expect(body["cond_reglement_id"] as? String == "1")
}

/// Situation invoice line sold from a lot, from `GET /invoices/{id}/lines` on Dolibarr v19+
@Test func invoiceLinePreviousLineBatchAndWarehouse() async throws {
	func decode(_ fields: String) throws -> DolibarrInvoiceLine {
		let json = """
		{
		  "id": "51", "rang": "1", "fk_facture": "5", "qty": "2", "subprice": "100", "tva_tx": "20", "remise_percent": "0",
		  "total_ht": "100", "total_tva": "20", "total_ttc": "120", "special_code": "0", "situation_percent": "50", \(fields)
		}
		"""
		return try JSONDecoder().decode(DolibarrInvoiceLine.self, from: Data(json.utf8))
	}
	let line = try decode(#""fk_prev_id": 41, "batch": "LOT-1", "fk_warehouse": "2""#)
	#expect(line.previousLineId == "41")
	#expect(line.batch == "LOT-1")
	#expect(line.warehouseId == "2")

	let data = try JSONEncoder().encode(line)
	let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
	#expect(body["fk_prev_id"] as? String == "41")
	#expect(body["batch"] == nil)
	#expect(body["fk_warehouse"] == nil)

	let redecoded = try JSONDecoder().decode(DolibarrInvoiceLine.self, from: data)
	#expect(redecoded != line)
	redecoded.batch = line.batch
	redecoded.warehouseId = line.warehouseId
	#expect(redecoded == line)

	let updated = DolibarrInvoiceLine()
	updated.copy(line)
	#expect(updated == line)
	#expect(updated.hashValue == line.hashValue)
	for field in [\DolibarrInvoiceLine.previousLineId, \.batch, \.warehouseId] {
		let edited = DolibarrInvoiceLine(copying: line)
		#expect(edited == line)
		edited[keyPath: field] = "other"
		#expect(edited != line)
	}

	for unset in [#""fk_prev_id": null, "batch": null, "fk_warehouse": null"#, #""fk_prev_id": "0", "batch": "", "fk_warehouse": 0"#] {
		let line = try decode(unset)
		#expect(line.previousLineId == nil)
		#expect(line.batch == nil)
		#expect(line.warehouseId == nil)
	}
}

// MARK: - Tickets

/// `GET /tickets/1` shaped like a MySQL server: numbers as strings, unset dates as `""`, contact IDs only
private let ticketJSON = """
{
    "id": "1",
    "entity": "1",
    "ref": "TS2611-0001",
    "track_id": "aB3dE5gH7jK9mN1p",
    "fk_soc": "7",
    "socid": "7",
    "fk_project": "3",
    "fk_contract": null,
    "fk_user_create": "1",
    "fk_user_assign": "2",
    "origin_email": "",
    "subject": "Printer not working",
    "message": "<p>The printer shows an error.</p>",
    "status": "3",
    "fk_statut": "3",
    "resolution": null,
    "progress": "40",
    "timing": null,
    "type_code": "ISSUE",
    "category_code": "OTHER",
    "severity_code": "HIGH",
    "type_label": "Issue",
    "category_label": "Other",
    "severity_label": "High",
    "datec": 1794610800,
    "date_creation": 1794610800,
    "date_read": 1794614400,
    "date_validation": 1794614400,
    "date_last_msg_sent": "",
    "date_close": "",
    "tms": 1794618000,
    "date_modification": 1794618000,
    "last_main_doc": null,
    "array_options": {"options_channel": "phone"},
    "contacts_ids": ["4", 5],
    "contacts_ids_internal": ["2"],
    "linkedObjectsIds": {"commande": {"12": "8"}},
    "messages": [
        {
            "id": "31",
            "fk_user_action": "2",
            "fk_user_action_socid": null,
            "fk_user_action_string": "Alice Martin",
            "datec": 1794618000,
            "datep": 1794618000,
            "subject": "Printer not working",
            "message": "<p>Please restart it.</p>",
            "private": 1
        },
        {
            "id": "30",
            "fk_user_action": null,
            "fk_user_action_socid": "",
            "fk_user_action_string": "",
            "datec": 1794610800,
            "datep": 1794610800,
            "subject": "Ticket TS2611-0001 created",
            "message": "<p>The printer shows an error.</p>",
            "private": 0
        }
    ]
}
"""

private func makeTicket() throws -> DolibarrTicket {
    try JSONDecoder().decode(DolibarrTicket.self, from: Data(ticketJSON.utf8))
}

@Test func decodeTicket() async throws {
    let ticket = try makeTicket()

    #expect(ticket.id == "1")
    #expect(ticket.ref == "TS2611-0001")
    #expect(ticket.trackId == "aB3dE5gH7jK9mN1p")
    #expect(ticket.thirdPartyId == "7")
    #expect(ticket.projectId == "3")
    #expect(ticket.contractId == nil)
    #expect(ticket.userCreateId == "1")
    #expect(ticket.createdByUserId == "1")
    #expect(ticket.userAssignId == "2")
    #expect(ticket.originEmail == nil)
    #expect(ticket.subject == "Printer not working")
    #expect(ticket.message == "<p>The printer shows an error.</p>")
    #expect(ticket.status == .ticketInProgress)
    #expect(ticket.isClosed == false)
    #expect(ticket.progress == 40)
    #expect(ticket.typeCode == "ISSUE")
    #expect(ticket.typeLabel == "Issue")
    #expect(ticket.categoryCode == "OTHER")
    #expect(ticket.severityCode == "HIGH")
    #expect(ticket.severityLabel == "High")
    #expect(ticket.dateCreated == Date(timeIntervalSince1970: 1794610800))
    #expect(ticket.dateRead == Date(timeIntervalSince1970: 1794614400))
    #expect(ticket.dateModified == Date(timeIntervalSince1970: 1794618000))
    #expect(ticket.dateLastMessageSent == nil)
    #expect(ticket.dateClosed == nil)
    #expect(ticket.notePublic == nil)
    #expect(ticket.arrayOptions?["channel"] == .string("phone"))
    #expect(ticket.externalContactIds == ["4", "5"])
    #expect(ticket.internalContactIds == ["2"])
    #expect(ticket.linkedObjectsIds?["commande"]?["12"] == "8")

    let messages = try #require(ticket.messages)
    #expect(messages.count == 2)
    #expect(messages[0].id == "31")
    #expect(messages[0].authorUserId == "2")
    #expect(messages[0].authorName == "Alice Martin")
    #expect(messages[0].isPrivate)
    #expect(messages[0].date == Date(timeIntervalSince1970: 1794618000))
    #expect(messages[0].trackId == nil)
    #expect(messages[1].authorUserId == nil)
    #expect(messages[1].authorThirdPartyId == nil)
    #expect(messages[1].authorName == nil)
    #expect(messages[1].isPrivate == false)
}

/// `GET /tickets` list entry: no messages, no contacts, `socid` only, unset codes and dates
@Test func decodeTicketListShape() async throws {
    let json = """
    {
        "id": "2", "ref": "TS2611-0002", "track_id": "zZ", "socid": "9", "fk_project": "0",
        "fk_user_assign": null, "subject": "Question", "message": "",
        "status": "0", "progress": null, "type_code": "", "category_code": null,
        "datec": "", "date_read": "", "date_close": 1794610800
    }
    """
    let ticket = try JSONDecoder().decode(DolibarrTicket.self, from: Data(json.utf8))

    #expect(ticket.id == "2")
    #expect(ticket.thirdPartyId == "9")
    #expect(ticket.projectId == nil)
    #expect(ticket.userAssignId == nil)
    #expect(ticket.status == .ticketNotRead)
    #expect(ticket.progress == nil)
    #expect(ticket.typeCode == nil)
    #expect(ticket.dateRead == nil)
    #expect(ticket.dateClosed == Date(timeIntervalSince1970: 1794610800))
    #expect(ticket.messages == nil)
}

/// Dolibarr v20 messages have no `datep` nor `subject`
@Test func decodeTicketMessageV20Shape() async throws {
    let json = """
    { "id": "5", "fk_user_action": "1", "fk_user_action_socid": null, "fk_user_action_string": "Admin", "message": "Hello", "datec": 1794610800, "private": "0" }
    """
    let message = try JSONDecoder().decode(DolibarrTicketMessage.self, from: Data(json.utf8))

    #expect(message.dateEvent == nil)
    #expect(message.subject == nil)
    #expect(message.date == Date(timeIntervalSince1970: 1794610800))
    #expect(message.isPrivate == false)
}

@Test func ticketStatusesUseTheirOwnCodes() async throws {
    #expect(DolibarrObjectStatus.tickets.map(\.code) == ["0", "1", "2", "3", "5", "7", "8", "9"])
    #expect(DolibarrObjectStatus.tickets.allSatisfy { $0.domain == .ticket })
    #expect(DolibarrTicket(statusCode: "8").isClosed)
    #expect(DolibarrTicket(statusCode: "9").isClosed)
    #expect(DolibarrTicket(statusCode: "4").status == .unknown)
}

@Test func ticketRoundTrip() async throws {
    let ticket = try makeTicket()
    let encoder = JSONEncoder()
    let decoder = JSONDecoder()
    let redecoded = try decoder.decode(DolibarrTicket.self, from: encoder.encode(ticket))

    // Read-only values are not encoded
    #expect(redecoded.statusCode == "")
    #expect(redecoded.trackId == "")
    #expect(redecoded.messages == nil)
    #expect(redecoded.typeLabel == nil)
    #expect(redecoded.userAssignId == nil)
    #expect(redecoded.subject == ticket.subject)
    #expect(redecoded.message == ticket.message)
    #expect(redecoded.thirdPartyId == ticket.thirdPartyId)
    #expect(redecoded.projectId == ticket.projectId)
    #expect(redecoded.typeCode == ticket.typeCode)
    #expect(redecoded.categoryCode == ticket.categoryCode)
    #expect(redecoded.severityCode == ticket.severityCode)
    #expect(redecoded.progress == ticket.progress)
    #expect(redecoded.arrayOptions == ticket.arrayOptions)
}

@Test func ticketCreateBody() async throws {
    let ticket = DolibarrTicket(
        subject: "Printer not working",
        message: "<p>Error</p>",
        thirdPartyId: "7",
        userAssignId: "2",
        typeCode: "ISSUE",
        progress: 150,
        statusCode: "3"
    )
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(ticket)) as? [String: Any])

    #expect(body["status"] == nil)
    #expect(body["fk_statut"] == nil)
    #expect(body["id"] == nil)
    #expect(body["ref"] == nil)
    #expect(body["track_id"] == nil)
    #expect(body["messages"] == nil)
    #expect(body["socid"] as? String == "7")
    #expect(body["fk_soc"] as? String == "7")
    #expect(body["fk_user_assign"] as? String == "2")
    #expect(body["type_code"] as? String == "ISSUE")
    #expect(body["progress"] as? Int == 100)
}

@Test func ticketUpdateBodyLeavesOutAssignedUser() async throws {
    let ticket = try makeTicket()
    ticket.thirdPartyId = nil
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(ticket)) as? [String: Any])

    #expect(body["id"] as? String == "1")
    #expect(body["fk_user_assign"] == nil)
    #expect(body["status"] == nil)
    #expect(body["date_close"] == nil)
    #expect(body["date_read"] == nil)
    // A removed third party is sent empty, so Dolibarr unlinks it
    #expect(body["socid"] as? String == "")
    #expect(body["fk_soc"] as? String == "")
}

@Test func ticketCopyIsEqualWithSameHash() async throws {
    let ticket = try makeTicket()
    let copy = DolibarrTicket(copying: ticket)
    #expect(copy == ticket)
    #expect(copy.hashValue == ticket.hashValue)
    #expect(copy.messages?.first !== ticket.messages?.first)

    copy.messages?[0].message = "Edited"
    #expect(copy != ticket)
    #expect(ticket.messages?[0].message == "<p>Please restart it.</p>")

    let other = DolibarrTicket()
    other.copy(ticket)
    #expect(other == ticket)
}

@Test func ticketsDifferingInAFieldAreNotEqual() async throws {
    let ticket = try makeTicket()
    let other = DolibarrTicket(copying: ticket)
    other.severityCode = "LOW"
    #expect(other != ticket)
    #expect(other.hashValue != ticket.hashValue)
}

@Test func ticketNewMessageBody() async throws {
    let message = DolibarrTicketMessage(message: "<p>Done</p>", isPrivate: true, trackId: "aB3dE5gH7jK9mN1p")
    let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(message)) as? [String: Any])

    #expect(body.count == 3)
    #expect(body["track_id"] as? String == "aB3dE5gH7jK9mN1p")
    #expect(body["message"] as? String == "<p>Done</p>")
    #expect(body["private"] as? Int == 1)

    message.isPrivate = false
    let publicBody = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(message)) as? [String: Any])
    #expect(publicBody["private"] as? Int == 0)
}

@Test func ticketNewMessageRequiresTrackIdAndMessage() async throws {
    #expect(throws: EncodingError.self) {
        try JSONEncoder().encode(DolibarrTicketMessage(message: "Hello"))
    }
    #expect(throws: EncodingError.self) {
        try JSONEncoder().encode(DolibarrTicketMessage(message: "", trackId: "abc"))
    }
}

/// `GET /setup/dictionary/ticket_types`, `ticket_categories` and `ticket_severities` responses
@Test func decodeTicketDictionaries() async throws {
    let decoder = JSONDecoder()
    let types = try decoder.decode([DolibarrTicketType].self, from: Data("""
    [{"rowid": "1", "code": "COM", "pos": "1", "label": "Commercial question", "use_default": "0", "description": null},
     {"rowid": 2, "code": "ISSUE", "pos": 2, "label": "Issue or bug", "use_default": "1", "description": ""}]
    """.utf8))
    #expect(types[0] == DolibarrTicketType(id: "1", code: "COM", label: "Commercial question", position: 1))
    #expect(types[1].id == "2")
    #expect(types[1].isDefault)
    #expect(types[1].description == nil)

    let categories = try decoder.decode([DolibarrTicketCategory].self, from: Data("""
    [{"rowid": "1", "code": "OTHER", "pos": "10", "label": "Other", "use_default": "1", "description": "Anything else"}]
    """.utf8))
    #expect(categories[0] == DolibarrTicketCategory(id: "1", code: "OTHER", label: "Other", position: 10, isDefault: true, description: "Anything else"))

    let severities = try decoder.decode([DolibarrTicketSeverity].self, from: Data("""
    [{"rowid": "3", "code": "HIGH", "pos": "30", "label": "High", "use_default": "0", "color": "ff0000", "description": null},
     {"rowid": "1", "code": "LOW", "pos": "10", "label": "Low", "use_default": "0", "color": "", "description": null}]
    """.utf8))
    #expect(severities[0].color == "ff0000")
    #expect(severities[1].color == nil)
}

@Test func decodeTicketUserPermissions() async throws {
    let json = """
    {
        "user": {
            "user": {"lire": 1},
            "self": {"creer": 1},
            "user_advance": {"readperms": 1},
            "self_advance": {"readperms": 1},
            "group_advance": {"read": 1}
        },
        "ticket": {
            "read": 1,
            "write": 1,
            "delete": 1,
            "manage_advance": 1,
            "export": 1,
            "view": {"all": 1}
        }
    }
    """
    let decoder = JSONDecoder()
    let permissions = try decoder.decode(DolibarrUserPermissions.self, from: Data(json.utf8))
    let ticket = try #require(permissions.ticket)

    #expect(ticket.read == 1)
    #expect(ticket.write == 1)
    #expect(ticket.delete == 1)
    #expect(ticket.manageAdvance == 1)
    #expect(ticket.export == 1)
    #expect(ticket.view?["all"] == 1)

    let redecoded = try decoder.decode(DolibarrUserPermissions.self, from: JSONEncoder().encode(permissions))
    #expect(redecoded == permissions)
}

/// Dolibarr v25 renamed an expense report's `date_create` to `date_creation`
@Test func decodeExpenseReportWithoutDateCreate() async throws {
	let json = """
	{
	  "id": "12",
	  "ref": "ER2611-0012",
	  "statut": "0",
	  "date_debut": 1743717600,
	  "date_fin": 1743804000,
	  "date_creation": 1743773588,
	  "date_modif": 1743773600,
	  "date_valid": "",
	  "date_approve": "",
	  "date_refuse": "",
	  "date_cancel": "",
	  "fk_user_author": "1",
	  "paid": "0",
	  "total_ht": "0.00000000",
	  "total_tva": "0.00000000",
	  "total_ttc": "0.00000000",
	  "lines": []
	}
	"""
	let expenseReport = try JSONDecoder().decode(DolibarrExpenseReport.self, from: Data(json.utf8))

	#expect(expenseReport.dateCreate == nil)
	#expect(expenseReport.dateCreated == Date(timeIntervalSince1970: 1743773588))
	#expect(expenseReport.dateModified == Date(timeIntervalSince1970: 1743773600))
}

// MARK: - Supplier invoice writes

/// `POST /supplierinvoices` body, with a free service line
@Test func encodeNewSupplierInvoiceBody() async throws {
	let line = DolibarrSupplierInvoiceLine(
		supplierProductRef: "SUP-REF-9",
		productTypeCode: "1",
		dateStart: 1793142000,
		dateEnd: 1795734000,
		taxRate: "20",
		unitPriceExclTax: "150",
		quantity: "2",
		description: "Maintenance"
	)
	let invoice = DolibarrSupplierInvoice(
		date: 1793142000,
		lines: [line],
		supplierRef: "INV-4412",
		label: "Maintenance contract",
		bankAccountId: "3",
		dueDate: 1795734000,
		paymentMethodId: "2",
		paymentTermsId: "7",
		thirdPartyId: "2",
		projectId: "5"
	)

	let data = try JSONEncoder().encode(invoice)
	let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
	#expect(body["socid"] as? String == "2")
	#expect(body["ref_supplier"] as? String == "INV-4412")
	#expect(body["label"] as? String == "Maintenance contract")
	#expect(body["fk_account"] as? String == "3")
	#expect(body["type"] as? String == "0")
	#expect(body["date"] as? Int == 1793142000)
	#expect(body["date_echeance"] as? Int == 1795734000)
	#expect(body["mode_reglement_id"] as? String == "2")
	#expect(body["cond_reglement_id"] as? String == "7")
	#expect(body["fk_project"] as? String == "5")
	// No ID, reference or status for a new supplier invoice: Dolibarr sets them
	for key in ["id", "ref", "status", "statut", "fk_facture_source"] {
		#expect(body[key] == nil, "\(key) should not be encoded")
	}

	let lines = try #require(body["lines"] as? [[String: Any]])
	#expect(lines.count == 1)
	// `POST /supplierinvoices` reads `desc` and `subprice` for the invoice's lines
	#expect(lines[0]["desc"] as? String == "Maintenance")
	#expect(lines[0]["subprice"] as? String == "150")
	#expect(lines[0]["qty"] as? String == "2")
	#expect(lines[0]["tva_tx"] as? String == "20")
	#expect(lines[0]["product_type"] as? String == "1")
	#expect(lines[0]["ref_supplier"] as? String == "SUP-REF-9")
	#expect(lines[0]["date_start"] as? Int == 1793142000)
	#expect(lines[0]["date_end"] as? Int == 1795734000)
	#expect(lines[0]["id"] == nil)
	#expect(lines[0]["rang"] == nil)
}

/// `POST /supplierinvoices/{id}/lines` and `PUT /supplierinvoices/{id}/lines/{lineid}` read `description` and `pu_ht`
@Test func encodeSupplierInvoiceLineBody() async throws {
	let line = DolibarrSupplierInvoiceLine(
		supplierInvoiceId: "9",
		supplierProductRef: "P1",
		productTypeCode: "0",
		taxRate: "20.0000",
		unitPriceExclTax: "50.00000000",
		discountRate: "10",
		productId: "1",
		quantity: "3",
		description: "Produit 1",
		id: "12",
		rang: "2"
	)

	let data = try JSONEncoder().encode(line)
	let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
	#expect(body["description"] as? String == "Produit 1")
	#expect(body["desc"] as? String == "Produit 1")
	#expect(body["pu_ht"] as? String == "50.00000000")
	#expect(body["subprice"] as? String == "50.00000000")
	#expect(body["tva_tx"] as? String == "20.0000")
	#expect(body["qty"] as? String == "3")
	#expect(body["remise_percent"] as? String == "10")
	#expect(body["fk_product"] as? String == "1")
	#expect(body["product_type"] as? String == "0")
	#expect(body["ref_supplier"] as? String == "P1")
	#expect(body["rang"] as? String == "2")
	#expect(body["date_start"] == nil)
	#expect(body["date_end"] == nil)

	let redecoded = try JSONDecoder().decode(DolibarrSupplierInvoiceLine.self, from: data)
	#expect(redecoded == line)
}

@Test func newLineDoesntEncodeEmptySortOrder() async throws {
	let line = DolibarrSupplierInvoiceLine(unitPriceExclTax: "10", quantity: "1", description: "Free line")
	let body = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(line)) as? [String: Any])
	#expect(body["id"] == nil)
	#expect(body["rang"] == nil)

	// A saved line without a sort order decodes with an empty one, and round trips
	let saved = DolibarrSupplierInvoiceLine(unitPriceExclTax: "10", quantity: "1", description: "Free line", id: "7")
	let redecoded = try JSONDecoder().decode(DolibarrSupplierInvoiceLine.self, from: JSONEncoder().encode(saved))
	#expect(redecoded.rang == "")
	#expect(redecoded == saved)
}

/// Line from `GET /supplierinvoices/{id}/lines`, with service dates as numbers
@Test func decodeSupplierInvoiceServiceLine() async throws {
	let json = """
	{
	  "id": "4",
	  "rang": "2",
	  "fk_facture_fourn": "9",
	  "fk_product": null,
	  "product_type": 1,
	  "desc": "Maintenance",
	  "description": "Maintenance",
	  "qty": "2",
	  "subprice": "150.00000000",
	  "pu_ht": "150.00000000",
	  "tva_tx": "20.0000",
	  "remise_percent": "0",
	  "total_ht": "300.00000000",
	  "total_tva": "60.00000000",
	  "total_ttc": "360.00000000",
	  "special_code": "0",
	  "date_start": 1793142000,
	  "date_end": "1795734000",
	  "ref_supplier": null
	}
	"""
	let line = try JSONDecoder().decode(DolibarrSupplierInvoiceLine.self, from: Data(json.utf8))

	#expect(line.productTypeCode == "1")
	#expect(line.productType == .service)
	#expect(line.dateStart == 1793142000)
	#expect(line.dateEnd == 1795734000)
	#expect(line.dateStarted == Date(timeIntervalSince1970: 1793142000))
	#expect(line.dateEnded == Date(timeIntervalSince1970: 1795734000))
	#expect(line.productId == nil)

	let redecoded = try JSONDecoder().decode(DolibarrSupplierInvoiceLine.self, from: JSONEncoder().encode(line))
	#expect(redecoded == line)
}

/// `PUT /supplierinvoices/{id}` body of a fetched credit note
@Test func encodeSupplierInvoiceUpdateBody() async throws {
	let json = """
	{
	  "id": "12",
	  "ref": "(PROV12)",
	  "ref_supplier": "AV-77",
	  "label": "Refund",
	  "socid": "2",
	  "status": "0",
	  "type": 2,
	  "paye": "0",
	  "fk_account": "3",
	  "fk_facture_source": 9,
	  "total_ht": "-50.00000000",
	  "total_tva": "-10.00000000",
	  "total_ttc": "-60.00000000",
	  "date": 1793142000,
	  "lines": []
	}
	"""
	let invoice = try JSONDecoder().decode(DolibarrSupplierInvoice.self, from: Data(json.utf8))
	#expect(invoice.label == "Refund")
	#expect(invoice.bankAccountId == "3")
	#expect(invoice.sourceInvoiceId == "9")
	#expect(invoice.type == .creditNote)

	invoice.label = "Refund for damaged goods"
	let data = try JSONEncoder().encode(invoice)
	let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
	#expect(body["id"] as? String == "12")
	#expect(body["label"] as? String == "Refund for damaged goods")
	#expect(body["fk_facture_source"] as? String == "9")
	#expect(body["type"] as? String == "2")
	#expect(body["status"] == nil)

	let redecoded = try JSONDecoder().decode(DolibarrSupplierInvoice.self, from: data)
	#expect(keepingStatus(of: invoice, in: redecoded) == invoice)
}

/// `GET /supplierinvoices/{id}` of a supplier invoice in another currency, with incoterms and VAT reverse charge
@Test func decodeSupplierInvoiceMoreFields() async throws {
	let json = """
	{
	  "id": "14",
	  "ref": "SI2612-0004",
	  "ref_supplier": "INV-2026-881",
	  "ref_ext": "ERP-5531",
	  "socid": "2",
	  "status": "1",
	  "type": "0",
	  "paye": "0",
	  "date": 1797681600,
	  "date_echeance": 1800273600,
	  "model_pdf": "canelle",
	  "vat_reverse_charge": 1,
	  "mode_reglement_id": "2",
	  "mode_reglement_code": "VIR",
	  "cond_reglement_id": "2",
	  "cond_reglement_code": "30D",
	  "fk_incoterms": "4",
	  "location_incoterms": "Hamburg",
	  "label_incoterms": "FCA",
	  "multicurrency_code": "USD",
	  "multicurrency_tx": "1.08000000",
	  "multicurrency_total_ht": "108.00000000",
	  "multicurrency_total_tva": "0.00000000",
	  "multicurrency_total_ttc": "108.00000000",
	  "total_localtax1": "0.00000000",
	  "total_localtax2": "0.00000000",
	  "total_ht": "100.00000000",
	  "total_tva": "0.00000000",
	  "total_ttc": "100.00000000",
	  "lines": []
	}
	"""
	let invoice = try JSONDecoder().decode(DolibarrSupplierInvoice.self, from: Data(json.utf8))

	#expect(invoice.refExt == "ERP-5531")
	#expect(invoice.pdfModel == "canelle")
	#expect(invoice.vatReverseCharge == "1")
	#expect(invoice.isVatReverseCharge)
	#expect(invoice.paymentMethodCode == "VIR")
	#expect(invoice.paymentTermsCode == "30D")
	#expect(invoice.incotermsId == "4")
	#expect(invoice.incotermsLocation == "Hamburg")
	#expect(invoice.incotermsLabel == "FCA")
	#expect(invoice.multicurrencyRate == "1.08000000")
	#expect(invoice.multicurrencyRateValue == 1.08)
	#expect(invoice.multicurrencyTotalExclTaxValue == 108)
	#expect(invoice.multicurrencyTotalTaxValue == 0)
	#expect(invoice.multicurrencyTotalInclTaxValue == 108)
	#expect(invoice.totalLocalTax1Value == 0)
	#expect(invoice.totalLocalTax2Value == 0)

	let data = try JSONEncoder().encode(invoice)
	let body = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
	#expect(body["ref_ext"] as? String == "ERP-5531")
	#expect(body["model_pdf"] as? String == "canelle")
	#expect(body["vat_reverse_charge"] as? String == "1")
	#expect(body["fk_incoterms"] as? String == "4")
	#expect(body["location_incoterms"] as? String == "Hamburg")
	#expect(body["multicurrency_tx"] as? String == "1.08000000")
	// Computed or filled in by Dolibarr
	for key in [
		"mode_reglement_code", "cond_reglement_code", "label_incoterms", "total_localtax1", "total_localtax2",
		"multicurrency_total_ht", "multicurrency_total_tva", "multicurrency_total_ttc"
	] {
		#expect(body[key] == nil, "\(key) should not be encoded")
	}

	let redecoded = try JSONDecoder().decode(DolibarrSupplierInvoice.self, from: data)
	#expect(redecoded.paymentMethodCode == nil)
	redecoded.paymentMethodCode = invoice.paymentMethodCode
	redecoded.paymentTermsCode = invoice.paymentTermsCode
	redecoded.incotermsLabel = invoice.incotermsLabel
	redecoded.totalLocalTax1 = invoice.totalLocalTax1
	redecoded.totalLocalTax2 = invoice.totalLocalTax2
	redecoded.multicurrencyTotalExclTax = invoice.multicurrencyTotalExclTax
	redecoded.multicurrencyTotalTax = invoice.multicurrencyTotalTax
	redecoded.multicurrencyTotalInclTax = invoice.multicurrencyTotalInclTax
	#expect(keepingStatus(of: invoice, in: redecoded) == invoice)

	let copy = DolibarrSupplierInvoice(copying: invoice)
	#expect(copy == invoice)
	copy.incotermsLocation = "Rotterdam"
	#expect(copy != invoice)
	#expect(copy.hashValue != invoice.hashValue)
	copy.copy(invoice)
	#expect(copy == invoice)
}

/// Unset values: an empty external reference, no incoterms and no VAT reverse charge
@Test func decodeSupplierInvoiceUnsetFields() async throws {
	let json = """
	{
	  "id": "15",
	  "ref": "(PROV15)",
	  "socid": "2",
	  "status": "0",
	  "type": "0",
	  "paye": "0",
	  "date": 1797681600,
	  "ref_ext": "",
	  "model_pdf": null,
	  "vat_reverse_charge": 0,
	  "mode_reglement_code": null,
	  "fk_incoterms": "0",
	  "location_incoterms": "",
	  "label_incoterms": null,
	  "multicurrency_tx": "1.00000000",
	  "lines": [],
	  "total_ht": "0.00000000",
	  "total_tva": "0.00000000",
	  "total_ttc": "0.00000000"
	}
	"""
	let invoice = try JSONDecoder().decode(DolibarrSupplierInvoice.self, from: Data(json.utf8))

	#expect(invoice.refExt == nil)
	#expect(invoice.pdfModel == nil)
	#expect(invoice.vatReverseCharge == "0")
	#expect(!invoice.isVatReverseCharge)
	#expect(invoice.paymentMethodCode == nil)
	#expect(invoice.incotermsId == nil)
	#expect(invoice.incotermsLocation == nil)
	#expect(invoice.incotermsLabel == nil)
	#expect(invoice.totalLocalTax1Value == nil)

	let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(invoice)) as? [String: Any])
	for key in ["ref_ext", "model_pdf", "fk_incoterms", "location_incoterms"] {
		#expect(body[key] == nil, "\(key) should not be encoded")
	}
	#expect(body["vat_reverse_charge"] as? String == "0")
}

/// Dolibarr returns supplier invoice timestamps as numbers, numeric strings, `""`, `0` or `null`
@Test func decodeSupplierInvoiceTimestamps() async throws {
	func decode(date: String, other: String) throws -> DolibarrSupplierInvoice {
		let json = """
		{
		  "id": "16",
		  "ref": "SI2612-0016",
		  "socid": "2",
		  "status": "1",
		  "type": "0",
		  "paye": "0",
		  "date": \(date),
		  "datec": \(other),
		  "date_validation": \(other),
		  "date_echeance": \(other),
		  "lines": [],
		  "total_ht": "0",
		  "total_tva": "0",
		  "total_ttc": "0"
		}
		"""
		return try JSONDecoder().decode(DolibarrSupplierInvoice.self, from: Data(json.utf8))
	}

	let strings = try decode(date: "\"1797681600\"", other: "\"1800273600\"")
	#expect(strings.date == 1797681600)
	#expect(strings.dateInvoiced == Date(timeIntervalSince1970: 1797681600))
	#expect(strings.dateCreation == 1800273600)
	#expect(strings.dateValidation == 1800273600)
	#expect(strings.dueDate == 1800273600)

	let zeros = try decode(date: "0", other: "\"0\"")
	#expect(zeros.date == 0)
	#expect(zeros.dateCreation == nil)
	#expect(zeros.dateValidation == nil)
	#expect(zeros.dueDate == nil)
	#expect(zeros.dateDue == nil)
	let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(zeros)) as? [String: Any])
	for key in ["date", "datec", "date_validation", "date_echeance"] {
		#expect(body[key] == nil, "\(key) should not be encoded")
	}

	let unset = try decode(date: "null", other: "\"\"")
	#expect(unset.date == 0)
	#expect(unset.dateCreation == nil)
	#expect(unset.dueDate == nil)
}

private func supplierInvoice(with fields: String) throws -> DolibarrSupplierInvoice {
	let json = """
	{
	  "id": "17", "ref": "SI2612-0017", "socid": "2", "status": "0", "type": "0", "paye": "0", "date": 1797681600,
	  "total_ht": "100", "total_tva": "20", "total_ttc": "120", "lines": [],
	  \(fields)
	}
	"""
	return try JSONDecoder().decode(DolibarrSupplierInvoice.self, from: Data(json.utf8))
}

/// Subtype, tax point date, payment reference, template invoice, transport mode and credit notes
@Test func supplierInvoiceOriginAndTaxFields() async throws {
	let invoice = try supplierInvoice(with: """
	"subtype": "4", "date_pointoftax": 1797768000, "payment_reference": "RF18539007547034", "fk_fac_rec_source": 6,
	"transport_mode_id": "3", "creditnote_ids": ["21", 22]
	""")
	#expect(invoice.subtypeId == "4")
	#expect(invoice.pointOfTaxDate == 1797768000)
	#expect(invoice.datePointOfTax == Date(timeIntervalSince1970: 1797768000))
	#expect(invoice.paymentReference == "RF18539007547034")
	#expect(invoice.templateInvoiceId == "6")
	#expect(invoice.transportModeId == "3")
	#expect(invoice.creditNoteIds == ["21", "22"])

	let data = try JSONEncoder().encode(invoice)
	let body = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
	#expect(body["subtype"] as? String == "4")
	#expect(body["date_pointoftax"] as? Int == 1797768000)
	#expect(body["payment_reference"] as? String == "RF18539007547034")
	#expect(body["fk_fac_rec_source"] as? String == "6")
	#expect(body["transport_mode_id"] == nil)
	#expect(body["creditnote_ids"] == nil)

	let redecoded = try JSONDecoder().decode(DolibarrSupplierInvoice.self, from: data)
	redecoded.transportModeId = invoice.transportModeId
	redecoded.creditNoteIds = invoice.creditNoteIds
	#expect(keepingStatus(of: invoice, in: redecoded) == invoice)

	let copy = DolibarrSupplierInvoice(copying: invoice)
	#expect(copy == invoice)
	for field in [\DolibarrSupplierInvoice.subtypeId, \.paymentReference, \.templateInvoiceId, \.transportModeId] {
		copy[keyPath: field] = "99"
		#expect(copy != invoice)
		#expect(copy.hashValue != invoice.hashValue)
		copy.copy(invoice)
		#expect(copy == invoice)
	}
	copy.pointOfTaxDate = nil
	#expect(copy != invoice)
	copy.copy(invoice)
	copy.creditNoteIds = []
	#expect(copy != invoice)
}

@Test func supplierInvoiceUnsetOriginAndTaxFields() async throws {
	for unset in ["null", "\"\"", "0"] {
		let invoice = try supplierInvoice(with: """
		"subtype": \(unset), "date_pointoftax": \(unset), "payment_reference": \(unset == "0" ? "null" : unset),
		"fk_fac_rec_source": \(unset), "transport_mode_id": \(unset), "creditnote_ids": null
		""")
		#expect(invoice.subtypeId == nil)
		#expect(invoice.datePointOfTax == nil)
		#expect(invoice.paymentReference == nil)
		#expect(invoice.templateInvoiceId == nil)
		#expect(invoice.transportModeId == nil)
		#expect(invoice.creditNoteIds == nil)

		let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(invoice)) as? [String: Any])
		for key in ["subtype", "date_pointoftax", "payment_reference", "fk_fac_rec_source"] {
			#expect(body[key] == nil, "\(key) should not be encoded")
		}
	}
	#expect(try supplierInvoice(with: #""creditnote_ids": []"#).creditNoteIds == [])
}

/// Discount line of a supplier invoice: the discount and parent line are read-only, the extra fields are saved
@Test func supplierInvoiceLineDiscountAndParent() async throws {
	func decode(_ value: String) throws -> DolibarrSupplierInvoiceLine {
		let json = """
		{
		  "id": "31", "rang": "2", "fk_facture_fourn": "17", "special_code": "0", "tva_tx": "20.0000", "subprice": "-50",
		  "remise_percent": "0", "total_ht": "-50", "total_tva": "-10", "total_ttc": "-60", "qty": "1", "info_bits": "2",
		  "fk_remise_except": \(value), "fk_parent_line": \(value)
		}
		"""
		return try JSONDecoder().decode(DolibarrSupplierInvoiceLine.self, from: Data(json.utf8))
	}
	let line = try decode("\"8\"")
	#expect(line.discountId == "8")
	#expect(line.parentLineId == "8")
	#expect(try decode("5").discountId == "5")
	for unset in ["null", "\"0\"", "\"\""] {
		#expect(try decode(unset).discountId == nil)
		#expect(try decode(unset).parentLineId == nil)
	}

	let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(line)) as? [String: Any])
	#expect(body["fk_remise_except"] == nil)
	#expect(body["fk_parent_line"] == nil)

	let copy = DolibarrSupplierInvoiceLine(copying: line)
	#expect(copy == line)
	for field in [\DolibarrSupplierInvoiceLine.discountId, \.parentLineId] {
		copy[keyPath: field] = nil
		#expect(copy != line)
		#expect(copy.hashValue != line.hashValue)
		copy.copy(line)
		#expect(copy == line)
	}

	let new = DolibarrSupplierInvoiceLine(quantity: "1", arrayOptions: ["batch": .string("A1")])
	let newBody = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(new)) as? [String: Any])
	#expect((newBody["array_options"] as? [String: Any])?["batch"] as? String == "A1")
}

/// The incoterms and the exchange rate are only saved by `POST /supplierinvoices`
@Test func encodeNewSupplierInvoiceMoreFields() async throws {
	let invoice = DolibarrSupplierInvoice(
		date: 1797681600,
		refExt: "ERP-5531",
		vatReverseCharge: "1",
		incotermsId: "4",
		incotermsLocation: "Hamburg",
		multicurrencyRate: "1.08",
		thirdPartyId: "2",
		multicurrencyCode: "USD"
	)
	let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(invoice)) as? [String: Any])
	#expect(body["ref_ext"] as? String == "ERP-5531")
	#expect(body["vat_reverse_charge"] as? String == "1")
	#expect(body["fk_incoterms"] as? String == "4")
	#expect(body["location_incoterms"] as? String == "Hamburg")
	#expect(body["multicurrency_code"] as? String == "USD")
	#expect(body["multicurrency_tx"] as? String == "1.08")
}

// MARK: - Users

/// User as returned by `GET /users/{id}` on Dolibarr develop (v24+), trimmed
private let userDevelopJSON = """
{
	"id": "5",
	"entity": "1",
	"status": "1",
	"statut": "1",
	"login": "jdoe",
	"admin": "0",
	"employee": "1",
	"civility_code": "MR",
	"gender": "man",
	"lastname": "Doe",
	"firstname": "John",
	"birth": 631152000,
	"email": "john@example.com",
	"personal_email": "",
	"office_phone": "+33 1 23 45 67 89",
	"office_fax": "",
	"user_mobile": "+33 6 12 34 56 78",
	"personal_mobile": null,
	"socialnetworks": {"linkedin": "jdoe"},
	"signature": "<p>John</p>",
	"address": "1 rue de la Paix",
	"zip": "75002",
	"town": "Paris",
	"country_id": "1",
	"country_code": "FR",
	"job": "Sales manager",
	"ref_employee": "E-042",
	"dateemployment": 1704067200,
	"dateemploymentend": "",
	"fk_user": "2",
	"fk_user_expense_validator": "3",
	"fk_user_holiday_validator": null,
	"socid": null,
	"contact_id": null,
	"photo": "john.jpg",
	"lang": "fr_FR",
	"datec": 1700000000,
	"datem": 1765000000,
	"datelastlogin": 1765100000,
	"datepreviouslogin": "",
	"note_public": "",
	"note_private": "Private",
	"array_options": {"options_badge": "A1"}
}
"""

/// User as returned by Dolibarr v18 for a user created with a login only
private let userLegacyJSON = """
{
	"id": "9",
	"entity": 0,
	"statut": 0,
	"login": "api",
	"admin": 1,
	"lastname": null,
	"firstname": null,
	"employee": 0,
	"birth": "",
	"fk_user": "0",
	"socid": "12",
	"contact_id": 4,
	"photo": "",
	"socialnetworks": [],
	"datem": "1700000500"
}
"""

private func makeUser() throws -> DolibarrUser {
	try JSONDecoder().decode(DolibarrUser.self, from: Data(userDevelopJSON.utf8))
}

private func userBody(_ user: DolibarrUser) throws -> [String: Any] {
	let data = try JSONEncoder().encode(user)
	return try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
}

@Test func userDecodesDevelopPayload() async throws {
	let user = try makeUser()
	#expect(user.id == "5")
	#expect(user.login == "jdoe")
	#expect(user.isAdmin == false)
	#expect(user.isEmployee)
	#expect(user.isExternal == false)
	#expect(user.status == .userEnabled)
	#expect(user.name == "John Doe")
	#expect(user.civilityCode == "MR")
	#expect(user.gender == "man")
	#expect(user.birth == 631152000)
	#expect(user.officePhone == "+33 1 23 45 67 89")
	#expect(user.userMobile == "+33 6 12 34 56 78")
	#expect(user.personalMobile == nil)
	#expect(user.socialnetworks == ["linkedin": "jdoe"])
	#expect(user.zipCode == "75002")
	#expect(user.city == "Paris")
	#expect(user.countryId == "1")
	#expect(user.countryCode == "FR")
	#expect(user.refEmployee == "E-042")
	#expect(user.dateEmployment == 1704067200)
	#expect(user.dateEmploymentEnd == nil)
	#expect(user.supervisorId == "2")
	#expect(user.expenseValidatorId == "3")
	#expect(user.holidayValidatorId == nil)
	#expect(user.photo == "john.jpg")
	#expect(user.lang == "fr_FR")
	#expect(user.dateLastLoggedIn == Date(timeIntervalSince1970: 1765100000))
	#expect(user.datePreviousLoggedIn == nil)
	#expect(user.dateCreated == Date(timeIntervalSince1970: 1700000000))
	#expect(user.dateModified == Date(timeIntervalSince1970: 1765000000))
	#expect(user.password == nil)
	#expect(user.arrayOptions?["badge"]?.stringValue == "A1")
}

@Test func userDecodesLegacyPayload() async throws {
	let user = try JSONDecoder().decode(DolibarrUser.self, from: Data(userLegacyJSON.utf8))
	#expect(user.id == "9")
	#expect(user.entityId == "0")
	#expect(user.status == .userDisabled)
	#expect(user.isAdmin)
	#expect(user.isEmployee == false)
	#expect(user.lastname == "")
	#expect(user.firstname == nil)
	#expect(user.name == "api")
	#expect(user.birth == nil)
	#expect(user.supervisorId == nil)
	#expect(user.socid == "12")
	#expect(user.contactId == "4")
	#expect(user.isExternal)
	#expect(user.photo == nil)
	#expect(user.socialnetworks == nil)
	#expect(user.dateModified == Date(timeIntervalSince1970: 1700000500))
}

@Test func userEncodesUpdateBody() async throws {
	let user = try makeUser()
	let body = try userBody(user)
	#expect(body["login"] as? String == "jdoe")
	#expect(body["lastname"] as? String == "Doe")
	#expect(body["fk_user"] as? String == "2")
	#expect(body["fk_user_expense_validator"] as? String == "3")
	#expect(body["fk_user_holiday_validator"] == nil)
	#expect(body["birth"] as? Int == 631152000)
	#expect(body["dateemployment"] as? Int == 1704067200)
	#expect(body["dateemploymentend"] == nil)
	#expect(body["status"] as? String == "1")
	#expect(body["statut"] as? String == "1")
	// Never sent: read-only, write-only when empty, or refused by Dolibarr
	for key in ["admin", "pass", "photo", "socid", "contact_id", "datem", "datelastlogin", "rights",
				"salary", "thm", "tjm", "national_registration_number"] {
		#expect(body[key] == nil, "\(key) shouldn't be encoded")
	}
}

@Test func userEncodesAdminOnlyWhenSet() async throws {
	let admin = try JSONDecoder().decode(DolibarrUser.self, from: Data(userLegacyJSON.utf8))
	#expect(try userBody(admin)["admin"] as? String == "1")

	// A new user: "0" would be refused by Dolibarr as an admin change
	let newUser = DolibarrUser(admin: "0", login: "new", lastname: "New")
	#expect(try userBody(newUser)["admin"] == nil)
}

@Test func userEncodesPasswordOnlyWhenNotEmpty() async throws {
	let user = DolibarrUser(login: "new", password: "", lastname: "New")
	#expect(try userBody(user)["pass"] == nil)
	user.password = "s3cret!"
	#expect(try userBody(user)["pass"] as? String == "s3cret!")
}

@Test func userClearsSupervisorWithEmptyString() async throws {
	let user = try makeUser()
	user.supervisorId = ""
	#expect(try userBody(user)["fk_user"] as? String == "")
}

@Test func userCopyIsEqualWithSameHash() async throws {
	let user = try makeUser()
	let copy = DolibarrUser(copying: user)
	#expect(copy == user)
	#expect(copy.hashValue == user.hashValue)

	// The write-only password doesn't make an edited copy differ
	copy.password = "s3cret!"
	#expect(copy == user)

	copy.job = "Director"
	#expect(copy != user)
}

@Test func userRoundTripKeepsWritableFields() async throws {
	let user = try makeUser()
	let redecoded = try JSONDecoder().decode(DolibarrUser.self, from: JSONEncoder().encode(user))
	#expect(redecoded.login == user.login)
	#expect(redecoded.lastname == user.lastname)
	#expect(redecoded.firstname == user.firstname)
	#expect(redecoded.email == user.email)
	#expect(redecoded.officePhone == user.officePhone)
	#expect(redecoded.socialnetworks == user.socialnetworks)
	#expect(redecoded.signature == user.signature)
	#expect(redecoded.zipCode == user.zipCode)
	#expect(redecoded.city == user.city)
	#expect(redecoded.countryId == user.countryId)
	#expect(redecoded.employee == user.employee)
	#expect(redecoded.job == user.job)
	#expect(redecoded.refEmployee == user.refEmployee)
	#expect(redecoded.dateEmployment == user.dateEmployment)
	#expect(redecoded.supervisorId == user.supervisorId)
	#expect(redecoded.expenseValidatorId == user.expenseValidatorId)
	#expect(redecoded.statusCode == user.statusCode)
	#expect(redecoded.arrayOptions == user.arrayOptions)
}

@Test func userGroupDecodesNameOrLegacyName() async throws {
	let json = """
	[
		{ "id": "1", "entity": "1", "name": "Sales", "nom": "Sales", "note": "Sales team" },
		{ "id": 2, "entity": 0, "nom": "Accounting", "note": "" }
	]
	"""
	let groups = try JSONDecoder().decode([DolibarrUserGroup].self, from: Data(json.utf8))
	#expect(groups.map(\.id) == ["1", "2"])
	#expect(groups.map(\.name) == ["Sales", "Accounting"])
	#expect(groups[0].note == "Sales team")
	#expect(groups[1].note == nil)
	#expect(groups[1].entityId == "0")
}

@Test func userGroupDecodesMembers() async throws {
	// GET /users/groups/{group}?load_members=1 returns the members keyed by user ID
	let json = """
	{
		"id": "3", "entity": "1", "name": "Sales", "note": "",
		"members": {
			"12": { "id": "12", "login": "jdoe", "lastname": "Doe", "firstname": "John", "email": "jdoe@example.com", "statut": "1", "usergroup_entity": [1],
				"rights": { "user": { "user": {}, "self": {}, "user_advance": {}, "self_advance": {}, "group_advance": {} } } },
			"2": { "id": 2, "login": "asmith", "lastname": "Smith", "firstname": null, "employee": "1", "status": 1 }
		}
	}
	"""
	let group = try JSONDecoder().decode(DolibarrUserGroup.self, from: Data(json.utf8))
	#expect(group.members.map(\.id) == ["2", "12"])
	#expect(group.members.map(\.login) == ["asmith", "jdoe"])
	#expect(group.members[1].email == "jdoe@example.com")

	let redecoded = try JSONDecoder().decode(DolibarrUserGroup.self, from: JSONEncoder().encode(group))
	#expect(redecoded.members.map(\.id) == ["2", "12"])
	#expect(DolibarrUserGroup(copying: group).members.map(\.login) == ["asmith", "jdoe"])

	// Members not loaded: an empty array, a missing key (Dolibarr v23+) or null
	let groups = try JSONDecoder().decode([DolibarrUserGroup].self, from: Data("""
	[
		{ "id": "1", "name": "Sales", "members": [] },
		{ "id": "2", "name": "Accounting" },
		{ "id": "3", "name": "Support", "members": null }
	]
	""".utf8))
	#expect(groups.allSatisfy { $0.members.isEmpty })
}

@Test func userPermissionsDecodeMissingNodesAsEmpty() async throws {
	let json = """
	{ "user": { "self": {"creer": 1, "password": 1} }, "societe": {"lire": 1} }
	"""
	let permissions = try JSONDecoder().decode(DolibarrUserPermissions.self, from: Data(json.utf8))
	#expect(permissions.user.canUpdateSelf)
	#expect(permissions.user.canChangeOwnPassword)
	#expect(permissions.user.canReadUsers == false)
	#expect(permissions.user.groupAdvance.isEmpty)

	// No user management right at all
	let none = try JSONDecoder().decode(DolibarrUserPermissions.self, from: Data(#"{ "societe": {"lire": 1} }"#.utf8))
	#expect(none.user.canReadUsers == false)
}

@Test func userPermissionsReadUserRights() async throws {
	let json = """
	{ "user": {"lire": 1, "creer": 1, "supprimer": 1, "password": 1}, "group_advance": {"read": 1} }
	"""
	let rights = try JSONDecoder().decode(DolibarrUserPermissionsUser.self, from: Data(json.utf8))
	#expect(rights.canReadUsers)
	#expect(rights.canCreateUsers)
	#expect(rights.canDeleteUsers)
	#expect(rights.canChangeUsersPassword)
	#expect(rights.canReadGroups)
	#expect(rights.canUpdateSelf == false)
}

// MARK: - Leave

/// `GET /holidays/{id}` from Dolibarr develop (v25): empty workflow dates are `null`
private let leaveDevelopJSON = """
{
	"id": "12",
	"ref": "HL2612-0004",
	"entity": "1",
	"fk_user": "5",
	"fk_type": "1",
	"fk_validator": "2",
	"description": "Summer holidays",
	"date_debut": 1784505600,
	"date_fin": 1785369600,
	"date_debut_gmt": 1784512800,
	"date_fin_gmt": 1785376800,
	"halfday": 2,
	"status": "2",
	"date_creation": 1765180000,
	"date_modification": 1765180500,
	"date_valid": 1765181000,
	"fk_user_valid": "5",
	"date_approval": null,
	"fk_user_approve": null,
	"date_refuse": null,
	"fk_user_refuse": null,
	"detail_refuse": "",
	"date_cancel": null,
	"fk_user_cancel": null,
	"fk_user_create": "5",
	"array_options": { "options_reason": "family" },
	"note_public": null,
	"note_private": null
}
"""

/// `GET /holidays/{id}` from Dolibarr v23: empty workflow dates are empty strings, and IDs and half days are strings
private let leaveV23JSON = """
{
	"id": "7",
	"ref": "HL2611-0001",
	"entity": "1",
	"fk_user": "5",
	"fk_type": "3",
	"fk_validator": "2",
	"description": null,
	"date_debut": "1763337600",
	"date_fin": "1763337600",
	"date_debut_gmt": "1763341200",
	"date_fin_gmt": "1763341200",
	"halfday": "-1",
	"status": 3,
	"date_creation": 1762000000,
	"date_valid": 1762000100,
	"fk_user_valid": "5",
	"date_approval": 1762100000,
	"fk_user_approve": "2",
	"date_refuse": "",
	"fk_user_refuse": "0",
	"detail_refuse": null,
	"date_cancel": "",
	"fk_user_cancel": "",
	"fk_user_create": "5"
}
"""

private func leaveBody(_ leave: DolibarrLeave) throws -> [String: Any] {
	let data = try JSONEncoder().encode(leave)
	return try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
}

@Test func leaveDecodesDevelopPayload() async throws {
	let leave = try JSONDecoder().decode(DolibarrLeave.self, from: Data(leaveDevelopJSON.utf8))
	#expect(leave.id == "12")
	#expect(leave.ref == "HL2612-0004")
	#expect(leave.userId == "5")
	#expect(leave.typeId == "1")
	#expect(leave.approverId == "2")
	#expect(leave.description == "Summer holidays")
	#expect(leave.status == .leaveAwaitingApproval)
	#expect(leave.dateStarted == Date(timeIntervalSince1970: 1784505600))
	#expect(leave.dateEnded == Date(timeIntervalSince1970: 1785369600))
	#expect(leave.dateStartGMT == 1784512800)
	#expect(leave.dateEndGMT == 1785376800)
	#expect(leave.halfDayCode == "2")
	#expect(leave.startsInAfternoon)
	#expect(leave.endsInMorning)
	#expect(leave.dateCreated == Date(timeIntervalSince1970: 1765180000))
	#expect(leave.dateModified == Date(timeIntervalSince1970: 1765180500))
	#expect(leave.dateValidated == Date(timeIntervalSince1970: 1765181000))
	#expect(leave.validatedByUserId == "5")
	#expect(leave.createdByUserId == "5")
	#expect(leave.dateApproved == nil)
	#expect(leave.userApprovedById == nil)
	#expect(leave.dateRefused == nil)
	#expect(leave.detailRefused == nil)
	#expect(leave.dateCanceled == nil)
	#expect(leave.arrayOptions?["reason"]?.stringValue == "family")
}

@Test func leaveDecodesV23Payload() async throws {
	let leave = try JSONDecoder().decode(DolibarrLeave.self, from: Data(leaveV23JSON.utf8))
	#expect(leave.id == "7")
	#expect(leave.typeId == "3")
	#expect(leave.description == nil)
	#expect(leave.status == .leaveApproved)
	#expect(leave.dateStart == 1763337600)
	#expect(leave.dateEnd == 1763337600)
	#expect(leave.halfDayCode == "-1")
	#expect(leave.startsInAfternoon)
	#expect(leave.endsInMorning == false)
	#expect(leave.dateApproved == Date(timeIntervalSince1970: 1762100000))
	#expect(leave.userApprovedById == "2")
	#expect(leave.dateRefuse == nil)
	#expect(leave.userRefusedById == nil)
	#expect(leave.dateCancel == nil)
	#expect(leave.userCanceledById == nil)
	#expect(leave.dateModified == nil)
}

@Test func leaveDecodesMissingHalfDayAsFullDays() async throws {
	let json = #"{ "id": "1", "fk_user": "5", "date_debut": 1784505600, "date_fin": 1784505600, "halfday": "", "status": "1" }"#
	let leave = try JSONDecoder().decode(DolibarrLeave.self, from: Data(json.utf8))
	#expect(leave.halfDayCode == "0")
	#expect(leave.startsInAfternoon == false)
	#expect(leave.endsInMorning == false)
	#expect(leave.status == .leaveDraft)
	#expect(leave.ref == "")
	#expect(leave.typeId == nil)
}

@Test func leaveStatuses() async throws {
	#expect(DolibarrLeave(statusCode: "1").status == .leaveDraft)
	#expect(DolibarrLeave(statusCode: "2").status == .leaveAwaitingApproval)
	#expect(DolibarrLeave(statusCode: "3").status == .leaveApproved)
	#expect(DolibarrLeave(statusCode: "4").status == .leaveCanceled)
	#expect(DolibarrLeave(statusCode: "5").status == .leaveRefused)
	// A leave draft is 1, not the generic draft 0
	#expect(DolibarrLeave(statusCode: "0").status == .unknown)
	#expect(DolibarrObjectStatus.leaves.allSatisfy { $0.domain == .leave })
}

@Test func leaveEncodesCreateBody() async throws {
	let leave = DolibarrLeave(
		userId: "5",
		typeId: "1",
		approverId: "2",
		description: "Summer holidays",
		dateStart: 1784505600,
		dateEnd: 1785369600,
		halfDayCode: DolibarrLeave.halfDayCode(startsInAfternoon: true, endsInMorning: false)
	)
	let body = try leaveBody(leave)
	#expect(body["fk_user"] as? String == "5")
	#expect(body["fk_type"] as? String == "1")
	#expect(body["fk_validator"] as? String == "2")
	#expect(body["description"] as? String == "Summer holidays")
	#expect(body["date_debut"] as? Int == 1784505600)
	#expect(body["date_fin"] as? Int == 1785369600)
	#expect(body["halfday"] as? String == "-1")
	#expect(body["id"] == nil)
	#expect(body["ref"] == nil)
}

@Test func leaveEncodesUpdateBodyWithoutWorkflowFields() async throws {
	let leave = try JSONDecoder().decode(DolibarrLeave.self, from: Data(leaveV23JSON.utf8))
	let body = try leaveBody(leave)
	#expect(body["id"] as? String == "7")
	#expect(body["date_debut"] as? Int == 1763337600)
	#expect(body["halfday"] as? String == "-1")
	// Refused by Dolibarr in the body: the ref, the status, the approver on update and the workflow fields
	for key in ["ref", "status", "statut", "fk_validator", "date_valid", "fk_user_valid", "date_approval", "fk_user_approve",
				"date_refuse", "fk_user_refuse", "detail_refuse", "date_cancel", "fk_user_cancel", "fk_user_create",
				"date_debut_gmt", "date_fin_gmt", "date_creation"] {
		#expect(body[key] == nil, "\(key) shouldn't be encoded")
	}
}

@Test func leaveHalfDayCodes() async throws {
	let cases: [String: (startsInAfternoon: Bool, endsInMorning: Bool)] = [
		"0": (false, false), "-1": (true, false), "1": (false, true), "2": (true, true)
	]
	for (code, halfDays) in cases {
		#expect(DolibarrLeave.halfDayCode(startsInAfternoon: halfDays.startsInAfternoon, endsInMorning: halfDays.endsInMorning) == code)
		let leave = DolibarrLeave(halfDayCode: code)
		#expect(leave.startsInAfternoon == halfDays.startsInAfternoon)
		#expect(leave.endsInMorning == halfDays.endsInMorning)
	}
}

@Test func leaveCopyKeepsAllFields() async throws {
	let leave = try JSONDecoder().decode(DolibarrLeave.self, from: Data(leaveV23JSON.utf8))
	let copy = DolibarrLeave(copying: leave)
	#expect(copy == leave)
	#expect(copy.hashValue == leave.hashValue)
	#expect(copy.userApprovedById == "2")

	let edited = DolibarrLeave()
	edited.copy(leave)
	#expect(edited == leave)

	edited.description = "Changed"
	#expect(edited != leave)
}

@Test func leaveRefusalEncodesReason() async throws {
	let data = try JSONEncoder().encode(DolibarrLeaveRefusal(reason: "Busy week"))
	let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: String])
	#expect(body == ["detail_refuse": "Busy week"])
}

@Test func leaveTypesDecodeDictionaryRows() async throws {
	let json = """
	[
		{ "rowid": "1", "code": "LEAVE_SICK", "label": "Sick leave", "affect": "0", "delay": "0", "newbymonth": "0.00000", "fk_country": null },
		{ "rowid": 3, "code": "LEAVE_PAID_FR", "label": "Paid vacation", "affect": 1, "delay": 30, "newbymonth": "2.08334", "fk_country": "1" }
	]
	"""
	let types = try JSONDecoder().decode([DolibarrLeaveType].self, from: Data(json.utf8))
	#expect(types.map(\.id) == ["1", "3"])
	#expect(types[0].affectsBalance == false)
	#expect(types[0].countryId == nil)
	#expect(types[1].code == "LEAVE_PAID_FR")
	#expect(types[1].affectsBalance)
	#expect(types[1].delay == 30)
	#expect(types[1].newByMonth == 2.08334)
	#expect(types[1].countryId == "1")
}

@Test func publicHolidaysDecodeFixedAndMovingDays() async throws {
	let json = """
	[
		{ "id": "1", "code": "NEWYEARDAY1", "dayrule": "", "day": "1", "month": "1", "year": "0", "fk_country": "0", "label": "New year day" },
		{ "id": 2, "code": "EASTERMONDAY", "dayrule": "eastermonday", "day": null, "month": null, "year": 0, "fk_country": "1" },
		{ "id": "3", "code": "BRIDGE2026", "dayrule": null, "day": "26", "month": "12", "year": "2026", "fk_country": "1", "label": "Bridge" }
	]
	"""
	let holidays = try JSONDecoder().decode([DolibarrPublicHoliday].self, from: Data(json.utf8))
	#expect(holidays[0].dayRule == nil)
	#expect(holidays[0].day == 1)
	#expect(holidays[0].month == 1)
	#expect(holidays[0].year == nil)
	#expect(holidays[0].countryId == nil)
	#expect(holidays[0].label == "New year day")
	#expect(holidays[1].id == "2")
	#expect(holidays[1].dayRule == "eastermonday")
	#expect(holidays[1].day == nil)
	#expect(holidays[1].label == "EASTERMONDAY")
	#expect(holidays[1].countryId == "1")
	#expect(holidays[2].year == 2026)
}

@Test func userPermissionsDecodeLeaveRights() async throws {
	let json = """
	{ "holiday": {"read": 1, "write": 1, "approve": "1", "define_holiday": 0} }
	"""
	let permissions = try JSONDecoder().decode(DolibarrUserPermissions.self, from: Data(json.utf8))
	let leave = try #require(permissions.leave)
	#expect(leave.canReadOwnLeave)
	#expect(leave.canRequestLeave)
	#expect(leave.canApproveLeave)
	#expect(leave.canReadAllLeave == false)
	#expect(leave.canRequestLeaveForAll == false)
	#expect(leave.canDeleteLeave == false)
	#expect(leave.canSetUpLeave == false)

	// No Holiday module or no leave right
	let none = try JSONDecoder().decode(DolibarrUserPermissions.self, from: Data(#"{ "societe": {"lire": 1} }"#.utf8))
	#expect(none.leave == nil)
}

// MARK: - Shipments

/// `GET /shipments/{id}` from Dolibarr v18: the line links its order line with `fk_origin_line`,
/// the shipment its order with `origin`, and the API removes the line taxes and totals
private let shipmentV18JSON = """
{
	"id": "12",
	"entity": "1",
	"ref": "SH2612-0003",
	"socid": "4",
	"ref_customer": "PO-778",
	"ref_client": null,
	"ref_ext": null,
	"statut": "1",
	"status": "1",
	"user_author_id": "1",
	"fk_user_author": "1",
	"fk_user_valid": "2",
	"date_creation": 1765000000,
	"date_valid": 1765003600,
	"date": 1765090000,
	"date_expedition": 1765090000,
	"date_shipping": 1765090000,
	"date_delivery": "",
	"fk_delivery_address": null,
	"model_pdf": "rouget",
	"modelpdf": "rouget",
	"shipping_method_id": "2",
	"shipping_method": "TRANS",
	"tracking_number": "TRK-0001",
	"tracking_url": "",
	"origin": "commande",
	"origin_id": "3",
	"billed": "0",
	"fk_project": "",
	"trueWeight": "1.5",
	"weight": null,
	"weight_units": "0",
	"trueWidth": "30",
	"width_units": "-2",
	"trueHeight": "20",
	"height_units": "-2",
	"trueDepth": "40",
	"depth_units": "-2",
	"trueSize": "40x30x20",
	"size_units": "-2",
	"fk_incoterms": "0",
	"location_incoterms": "",
	"total_ht": 40,
	"total_tva": 8,
	"total_ttc": 48,
	"multicurrency_code": "EUR",
	"linkedObjectsIds": { "commande": { "5": "3" } },
	"note_public": "Leave at reception",
	"note_private": null,
	"array_options": [],
	"lines": [
		{
			"id": "21",
			"rowid": "21",
			"line_id": "21",
			"fk_origin": "orderline",
			"fk_origin_line": "7",
			"origin_line_id": "7",
			"origin_id": null,
			"fk_expedition": "12",
			"entrepot_id": "1",
			"details_entrepot": [{ "entrepot_id": "1", "qty_shipped": "2", "line_id": "21" }],
			"qty_asked": "5",
			"qty_shipped": "2",
			"qty": "2",
			"fk_product": "6",
			"product_ref": "WIDGET",
			"product_label": "Widget",
			"product_type": "0",
			"product_tobatch": "0",
			"label": null,
			"desc": "Blue widget",
			"rang": "1",
			"weight": "0.75",
			"weight_units": "0",
			"volume": null,
			"volume_units": null,
			"subprice": "20.00000000",
			"detail_batch": null,
			"array_options": []
		}
	]
}
"""

/// `GET /shipments/{id}` from Dolibarr develop: a closed shipment with a numeric ID, a line grouping
/// two warehouses (`entrepot_id` `0`, summed `qty_shipped`) and a line shipping a lot
private let shipmentDevelopJSON = """
{
	"id": 15,
	"entity": "1",
	"ref": "SH2612-0007",
	"socid": "4",
	"ref_customer": "PO-779",
	"ref_client": null,
	"status": "2",
	"statut": "2",
	"signed_status": "0",
	"user_author_id": "1",
	"fk_user_author": "1",
	"user_creation_id": "1",
	"fk_user_valid": "1",
	"date_creation": 1765100000,
	"date_valid": 1765100600,
	"date": 1765180000,
	"date_expedition": 1765180000,
	"date_shipping": 1765180000,
	"date_delivery": 1765360000,
	"fk_delivery_address": "9",
	"model_pdf": "espadon",
	"shipping_method_id": "4",
	"shipping_method": "COLSUI",
	"tracking_number": "6A12345678901",
	"tracking_url": "<a target=\\"_blank\\" href=\\"https://www.laposte.fr/outils/suivre-vos-envois?code=6A12345678901\\">6A12345678901</a>",
	"origin": "commande",
	"origin_type": "commande",
	"origin_id": "3",
	"billed": "1",
	"fk_project": "2",
	"trueWeight": "3.2",
	"weight": null,
	"weight_units": "0",
	"trueWidth": null,
	"trueHeight": null,
	"trueDepth": null,
	"size_units": null,
	"fk_incoterms": "1",
	"location_incoterms": "Paris",
	"total_ht": 140,
	"total_tva": 28,
	"total_ttc": 168,
	"linkedObjectsIds": { "commande": { "7": "3" }, "facture": { "9": "11" } },
	"note_public": null,
	"note_private": null,
	"lines": [
		{
			"id": "30",
			"fk_expedition": 15,
			"fk_element": "3",
			"origin_id": "3",
			"fk_elementdet": "8",
			"origin_line_id": "8",
			"element_type": "commande",
			"entrepot_id": 0,
			"details_entrepot": [
				{ "entrepot_id": "1", "qty_shipped": "3", "line_id": "30" },
				{ "entrepot_id": "2", "qty_shipped": "1", "line_id": "31" }
			],
			"qty_asked": "4",
			"qty_shipped": 4,
			"qty": 4,
			"fk_product": "6",
			"product_ref": "WIDGET",
			"product_label": "Widget",
			"product_type": "0",
			"product_tobatch": "0",
			"description": "Blue widget",
			"desc": "Blue widget",
			"rang": "1",
			"subprice": "20.00000000",
			"detail_batch": null,
			"array_options": { "options_packing": "box" }
		},
		{
			"id": "32",
			"fk_expedition": 15,
			"fk_element": "3",
			"fk_elementdet": "9",
			"element_type": "commande",
			"entrepot_id": "1",
			"details_entrepot": [{ "entrepot_id": "1", "qty_shipped": "2", "line_id": "32" }],
			"qty_asked": "2",
			"qty_shipped": "2",
			"qty": "2",
			"fk_product": "11",
			"product_ref": "SERUM",
			"product_label": "Serum",
			"product_type": "0",
			"product_tobatch": "1",
			"description": null,
			"desc": null,
			"rang": "2",
			"subprice": "50.00000000",
			"detail_batch": [
				{
					"id": "4",
					"entity": null,
					"fk_expeditiondet": "32",
					"batch": "LOT-2026-A",
					"qty": "2",
					"dluo_qty": "2",
					"fk_origin_stock": "9",
					"fk_warehouse": "1",
					"entrepot_id": null,
					"sellby": 1798761600,
					"eatby": "",
					"array_options": []
				}
			],
			"array_options": []
		}
	]
}
"""

/// `GET /shipments/{id}` from Dolibarr develop with `SHIPMENT_STANDALONE`: a draft shipment without an order,
/// whose totals Dolibarr leaves `null`, and a free line
private let shipmentStandaloneJSON = """
{
	"id": 16,
	"ref": "(PROV16)",
	"socid": "4",
	"status": "0",
	"statut": "0",
	"origin": "commande",
	"origin_type": "commande",
	"origin_id": null,
	"total_ht": null,
	"total_tva": null,
	"total_ttc": null,
	"linkedObjectsIds": null,
	"lines": [
		{
			"id": "40",
			"rowid": "40",
			"fk_expedition": 16,
			"description": "Spare parts kit",
			"desc": "Spare parts kit",
			"qty": "3",
			"qty_shipped": "3",
			"fk_entrepot": "1",
			"entrepot_id": "1",
			"fk_product": null,
			"product_type": 0,
			"product_ref": null,
			"product_label": null,
			"weight": null,
			"rang": "1",
			"fk_element": null,
			"fk_elementdet": null,
			"element_type": null,
			"fk_unit": "1",
			"array_options": []
		}
	]
}
"""

private func jsonBody(_ value: some Encodable) throws -> [String: Any] {
	let data = try JSONEncoder().encode(value)
	return try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
}

@Test func shipmentDecodesV18Payload() async throws {
	let shipment = try JSONDecoder().decode(DolibarrShipment.self, from: Data(shipmentV18JSON.utf8))
	#expect(shipment.id == "12")
	#expect(shipment.ref == "SH2612-0003")
	#expect(shipment.thirdPartyId == "4")
	#expect(shipment.customerRef == "PO-778")
	#expect(shipment.status == .validated)
	#expect(shipment.originType == "commande")
	#expect(shipment.originId == "3")
	#expect(shipment.shippingMethodId == "2")
	#expect(shipment.shippingMethodCode == "TRANS")
	#expect(shipment.trackingNumber == "TRK-0001")
	#expect(shipment.trackingUrl == nil)
	#expect(shipment.dateShipped == Date(timeIntervalSince1970: 1765090000))
	#expect(shipment.dateDelivery == nil)
	#expect(shipment.weight == "1.5")
	#expect(shipment.weightUnits == "0")
	#expect(shipment.width == "30")
	#expect(shipment.height == "20")
	#expect(shipment.depth == "40")
	#expect(shipment.sizeUnits == "-2")
	#expect(shipment.deliveryAddressId == nil)
	#expect(shipment.incotermsId == nil)
	#expect(shipment.incotermsLocation == nil)
	#expect(shipment.pdfModel == "rouget")
	#expect(shipment.isBilled == false)
	#expect(shipment.projectId == nil)
	#expect(shipment.totalExclTax == "40")
	#expect(shipment.totalInclTaxValue == 48)
	#expect(shipment.linkedOrdersIds == ["5": "3"])
	#expect(shipment.notePublic == "Leave at reception")
	#expect(shipment.dateCreated == Date(timeIntervalSince1970: 1765000000))
	#expect(shipment.dateValidated == Date(timeIntervalSince1970: 1765003600))
	#expect(shipment.createdByUserId == "1")
	#expect(shipment.validatedByUserId == "2")

	let line = try #require(shipment.lines.first)
	#expect(shipment.lines.count == 1)
	#expect(line.id == "21")
	#expect(line.rang == "1")
	#expect(line.shipmentId == "12")
	#expect(line.originLineId == "7")
	#expect(line.originId == nil)
	#expect(line.originType == nil)
	#expect(line.warehouseId == "1")
	#expect(line.quantityShipped == "2")
	#expect(line.quantityOrdered == "5")
	#expect(line.quantityShippedValue == 2)
	#expect(line.productId == "6")
	#expect(line.productRef == "WIDGET")
	#expect(line.productLabel == "Widget")
	#expect(line.productType == .product)
	#expect(line.productToBatch == "0")
	#expect(line.description == "Blue widget")
	#expect(line.unitPriceExclTax == "20.00000000")
	#expect(line.weight == "0.75")
	#expect(line.warehouseDetails == [DolibarrShipmentLineWarehouse(warehouseId: "1", quantityShipped: "2", lineId: "21")])
	#expect(line.batches == nil)
	#expect(line.arrayOptions == nil)
}

@Test func shipmentDecodesDevelopPayloadWithWarehousesAndLots() async throws {
	let shipment = try JSONDecoder().decode(DolibarrShipment.self, from: Data(shipmentDevelopJSON.utf8))
	#expect(shipment.id == "15")
	#expect(shipment.status == .shipmentClosed)
	#expect(shipment.customerRef == "PO-779")
	#expect(shipment.originType == "commande")
	#expect(shipment.originId == "3")
	#expect(shipment.dateDelivery == Date(timeIntervalSince1970: 1765360000))
	#expect(shipment.deliveryAddressId == "9")
	#expect(shipment.trackingUrl?.contains("laposte.fr") == true)
	#expect(shipment.weight == "3.2")
	#expect(shipment.width == nil)
	#expect(shipment.sizeUnits == nil)
	#expect(shipment.incotermsId == "1")
	#expect(shipment.incotermsLocation == "Paris")
	#expect(shipment.isBilled)
	#expect(shipment.projectId == "2")
	#expect(shipment.linkedInvoiceIds == ["9": "11"])
	#expect(shipment.lines.count == 2)

	// Two warehouses: the grouped line has no warehouse of its own
	let grouped = shipment.lines[0]
	#expect(grouped.shipmentId == "15")
	#expect(grouped.originLineId == "8")
	#expect(grouped.originId == "3")
	#expect(grouped.originType == "commande")
	#expect(grouped.warehouseId == nil)
	#expect(grouped.quantityShipped == "4")
	#expect(grouped.quantityOrderedValue == 4)
	#expect(grouped.warehouseDetails?.count == 2)
	#expect(grouped.warehouseDetails?[1].warehouseId == "2")
	#expect(grouped.warehouseDetails?[1].quantityShippedValue == 1)
	#expect(grouped.warehouseDetails?[1].lineId == "31")
	#expect(grouped.arrayOptions?["packing"] == .string("box"))

	let lot = shipment.lines[1]
	#expect(lot.originLineId == "9")
	#expect(lot.warehouseId == "1")
	#expect(lot.productToBatch == "1")
	#expect(lot.description == nil)
	let batch = try #require(lot.batches?.first)
	#expect(lot.batches?.count == 1)
	#expect(batch.id == "4")
	#expect(batch.batch == "LOT-2026-A")
	#expect(batch.quantity == "2")
	#expect(batch.quantityValue == 2)
	#expect(batch.originStockId == "9")
	#expect(batch.warehouseId == "1")
	#expect(batch.sellByDate == Date(timeIntervalSince1970: 1798761600))
	#expect(batch.eatByDate == nil)
}

@Test func shipmentDecodesStandalonePayloadWithNullTotals() async throws {
	let shipment = try JSONDecoder().decode(DolibarrShipment.self, from: Data(shipmentStandaloneJSON.utf8))
	#expect(shipment.id == "16")
	#expect(shipment.status == .draft)
	#expect(shipment.originId == nil)
	#expect(shipment.totalExclTax == "0.00")
	#expect(shipment.totalTax == "0.00")
	#expect(shipment.totalInclTax == "0.00")
	#expect(shipment.linkedOrdersIds == nil)

	let line = try #require(shipment.lines.first)
	#expect(line.id == "40")
	#expect(line.originLineId == nil)
	#expect(line.originId == nil)
	#expect(line.originType == nil)
	#expect(line.warehouseId == "1")
	#expect(line.quantityShipped == "3")
	#expect(line.productId == nil)
	#expect(line.productTypeCode == "0")
	#expect(line.description == "Spare parts kit")
	#expect(line.unitId == "1")
}

@Test func shipmentDecodesLegacyCustomerRefAndMissingLines() async throws {
	let json = #"{ "id": "3", "ref": "SH1", "socid": "2", "ref_customer": "", "ref_client": "OLD-REF", "status": "-1" }"#
	let shipment = try JSONDecoder().decode(DolibarrShipment.self, from: Data(json.utf8))
	#expect(shipment.customerRef == "OLD-REF")
	#expect(shipment.lines.isEmpty)
	#expect(shipment.status == .canceled)
	#expect(shipment.totalExclTax == "0.00")
}

@Test func shipmentCreateBodySendsBothFieldNamesAndNoReadOnlyFields() async throws {
	let line = DolibarrShipmentLine(
		originLineId: "8",
		originId: "3",
		originType: "commande",
		warehouseId: "1",
		quantityShipped: "2",
		quantityOrdered: "4",
		productRef: "WIDGET",
		productToBatch: "1",
		unitPriceExclTax: "20",
		warehouseDetails: [DolibarrShipmentLineWarehouse(warehouseId: "1", quantityShipped: "2", lineId: "30")],
		batches: [DolibarrShipmentLineBatch(id: "4", batch: "LOT-2026-A", quantity: "2", originStockId: "9", warehouseId: "1", sellBy: 1798761600)]
	)
	let shipment = DolibarrShipment(
		lines: [line],
		customerRef: "PO-780",
		originType: "commande",
		originId: "3",
		shippingMethodId: "2",
		shippingMethodCode: "TRANS",
		trackingNumber: "TRK-0002",
		trackingUrl: "https://example.com/track",
		dateShipping: 1765180000,
		deliveryDate: 1765360000,
		weight: "1.5",
		weightUnits: "0",
		width: "30",
		height: "20",
		depth: "40",
		sizeUnits: "-2",
		incotermsId: "1",
		incotermsLocation: "Paris",
		lastMainDoc: "expedition/SH1/SH1.pdf",
		billed: "1",
		thirdPartyId: "4"
	)
	let body = try jsonBody(shipment)

	#expect(body["socid"] as? String == "4")
	#expect(body["ref_customer"] as? String == "PO-780")
	#expect(body["origin_type"] as? String == "commande")
	#expect(body["origin"] as? String == "commande")
	#expect(body["origin_id"] as? String == "3")
	#expect(body["shipping_method_id"] as? String == "2")
	#expect(body["tracking_number"] as? String == "TRK-0002")
	#expect(body["date_shipping"] as? Int == 1765180000)
	#expect(body["date_expedition"] as? Int == 1765180000)
	#expect(body["date_delivery"] as? Int == 1765360000)
	#expect(body["weight"] as? String == "1.5")
	#expect(body["trueWeight"] as? String == "1.5")
	#expect(body["weight_units"] as? String == "0")
	#expect(body["sizeW"] as? String == "30")
	#expect(body["trueWidth"] as? String == "30")
	#expect(body["sizeH"] as? String == "20")
	#expect(body["trueHeight"] as? String == "20")
	#expect(body["sizeS"] as? String == "40")
	#expect(body["trueDepth"] as? String == "40")
	#expect(body["size_units"] as? String == "-2")
	#expect(body["fk_incoterms"] as? String == "1")
	#expect(body["location_incoterms"] as? String == "Paris")
	for key in ["id", "ref", "status", "statut", "shipping_method", "tracking_url", "last_main_doc", "billed", "fk_delivery_address"] {
		#expect(body[key] == nil, "\(key) should not be sent")
	}

	let lines = try #require(body["lines"] as? [[String: Any]])
	let lineBody = try #require(lines.first)
	#expect(lineBody["fk_elementdet"] as? String == "8")
	#expect(lineBody["origin_line_id"] as? String == "8")
	#expect(lineBody["fk_element"] as? String == "3")
	#expect(lineBody["origin_id"] as? String == "3")
	#expect(lineBody["element_type"] as? String == "commande")
	#expect(lineBody["origin_type"] as? String == "commande")
	#expect(lineBody["entrepot_id"] as? String == "1")
	#expect(lineBody["qty"] as? String == "2")
	for key in ["id", "rang", "qty_asked", "qty_shipped", "product_ref", "product_tobatch", "subprice", "details_entrepot", "fk_expedition"] {
		#expect(lineBody[key] == nil, "\(key) should not be sent")
	}
	let batches = try #require(lineBody["detail_batch"] as? [[String: Any]])
	#expect(batches.count == 1)
	#expect(Set(batches[0].keys) == ["fk_origin_stock", "qty"])
	#expect(batches[0]["fk_origin_stock"] as? String == "9")
	#expect(batches[0]["qty"] as? String == "2")
}

@Test func shipmentUpdateBodyLeavesOutLinesAndStatus() async throws {
	let shipment = try JSONDecoder().decode(DolibarrShipment.self, from: Data(shipmentDevelopJSON.utf8))
	shipment.trackingNumber = "6A99999999999"
	let body = try jsonBody(shipment)

	#expect(body["id"] as? String == "15")
	#expect(body["tracking_number"] as? String == "6A99999999999")
	#expect(body["trueWeight"] as? String == "3.2")
	#expect(body["fk_delivery_address"] as? String == "9")
	#expect(body["lines"] == nil)
	#expect(body["status"] == nil)
	#expect(body["statut"] == nil)
	#expect(body["tracking_url"] == nil)
	#expect(body["trueWidth"] == nil)
}

@Test func shipmentStatusesMapEveryCode() async throws {
	let codes = ["-1": DolibarrObjectStatus.canceled, "0": .draft, "1": .validated, "2": .shipmentClosed, "3": .shipmentInProgress]
	for (code, expected) in codes {
		#expect(DolibarrShipment(statusCode: code).status == expected)
	}
	#expect(DolibarrShipment(statusCode: "9").status == .unknown)
	#expect(DolibarrObjectStatus.shipmentClosed.domain == .shipment)
	#expect(DolibarrObjectStatus.shipments.count == 5)
}

@Test func shipmentCopyIsEqualWithSameHash() async throws {
	let shipment = try JSONDecoder().decode(DolibarrShipment.self, from: Data(shipmentDevelopJSON.utf8))
	let copy = DolibarrShipment(copying: shipment)
	#expect(copy == shipment)
	#expect(copy.hashValue == shipment.hashValue)

	let retracked = DolibarrShipment(copying: shipment)
	retracked.trackingNumber = "OTHER"
	#expect(retracked != shipment)
	#expect((retracked as CommonBusinessObject) != (shipment as CommonBusinessObject))

	let line = shipment.lines[1]
	let lineCopy = DolibarrShipmentLine(copying: line)
	#expect(lineCopy == line)
	#expect(lineCopy.hashValue == line.hashValue)
	lineCopy.batches = nil
	#expect(lineCopy != line)
}

@Test func shipmentLineIsNotEqualToOrderLineWithSameFields() async throws {
	let shipmentLine = DolibarrShipmentLine(id: "1", rang: "1")
	let orderLine = DolibarrOrderLine(id: "1", rang: "1")
	#expect((shipmentLine as CommonBusinessObjectLine) != (orderLine as CommonBusinessObjectLine))
}

@Test func commercialTransactionDecodesMissingTotalsAndLinkedShipments() async throws {
	let json = #"{ "id": 7, "ref": "CO2612-0001", "socid": "2", "lines": [], "linkedObjectsIds": { "shipping": { "12": "1" } } }"#
	let order = try JSONDecoder().decode(DolibarrOrder.self, from: Data(json.utf8))
	#expect(order.id == "7")
	#expect(order.totalExclTax == "0.00")
	#expect(order.totalTax == "0.00")
	#expect(order.totalInclTax == "0.00")
	#expect(order.linkedShipmentIds == ["12": "1"])
}

@Test func userPermissionsDecodeShipmentRights() async throws {
	let json = """
	{
		"expedition": {
			"lire": 1,
			"creer": "1",
			"supprimer": 0,
			"shipping_advance": { "validate": 1, "send": "1" },
			"shipment": { "export": 1 },
			"delivery": { "lire": 1 }
		}
	}
	"""
	let permissions = try JSONDecoder().decode(DolibarrUserPermissions.self, from: Data(json.utf8))
	let shipment = try #require(permissions.shipment)
	#expect(shipment.canReadShipments)
	#expect(shipment.canCreateShipments)
	#expect(shipment.canValidateShipments)
	#expect(shipment.canDeleteShipments == false)
	#expect(shipment.canSendShipments)
	#expect(shipment.canExportShipments)
	#expect(shipment.shippingAdvance["validate"] == 1)

	// Dolibarr only returns the nodes holding a granted right
	let readOnly = try JSONDecoder().decode(DolibarrUserPermissions.self, from: Data(#"{ "expedition": {"lire": 1} }"#.utf8))
	let readOnlyShipment = try #require(readOnly.shipment)
	#expect(readOnlyShipment.canReadShipments)
	#expect(readOnlyShipment.canCreateShipments == false)
	#expect(readOnlyShipment.shippingAdvance.isEmpty)
	#expect(readOnlyShipment.canSendShipments == false)
	#expect(readOnlyShipment.canExportShipments == false)

	// No Expedition module or no shipment right
	let none = try JSONDecoder().decode(DolibarrUserPermissions.self, from: Data(#"{ "societe": {"lire": 1} }"#.utf8))
	#expect(none.shipment == nil)
}

/// Since Dolibarr v24.0.4, non-admin users get the version as a number, without the patch version
@Test(arguments: [
	(#""24.0.4""#, "24.0.4"),
	(#""25.0.0-alpha""#, "25.0.0-alpha"),
	("24", "24.0"),
	("24.0", "24.0")
])
func decodeStatusVersion(json: String, expected: String) throws {
	let data = Data(#"{ "success": { "code": 200, "access_locked": "0", "dolibarr_version": \#(json) } }"#.utf8)
	let status = try JSONDecoder().decode(DolibarrStatus.self, from: data)
	#expect(status.success.dolibarrVersion == expected)
	#expect(status.success.accessLocked == "0")
	#expect(status.success.environment == nil)
}

// MARK: - Quotes

/// `GET /proposals/{id}?contact_list=0` response on Dolibarr develop: a signed quote in another currency
private let signedQuoteJSON = """
{
  "id": "42",
  "ref": "PR2612-0042",
  "ref_client": "PO-778",
  "ref_ext": "CRM-1234",
  "socid": "5",
  "statut": "2",
  "status": "2",
  "lines": [],
  "total_ht": "1000.00000000",
  "total_tva": "200.00000000",
  "total_ttc": "1200.00000000",
  "datep": 1796083200,
  "datev": 1796169600,
  "fin_validite": 1798761600,
  "date_signature": 1796342400,
  "date_cloture": 1796342400,
  "user_author_id": "1",
  "user_closing_id": "3",
  "mode_reglement_id": "2",
  "cond_reglement_id": "8",
  "deposit_percent": "30",
  "fk_account": "4",
  "availability_id": "1",
  "shipping_method_id": "2",
  "warehouse_id": "6",
  "fk_incoterms": "4",
  "location_incoterms": "Le Havre",
  "label_incoterms": "Free On Board",
  "demand_reason_id": "1",
  "multicurrency_code": "USD",
  "multicurrency_tx": "1.08000000",
  "multicurrency_total_ht": "1080.00000000",
  "multicurrency_total_tva": "216.00000000",
  "multicurrency_total_ttc": "1296.00000000",
  "contacts_ids": ["12"],
  "contacts_ids_internal": ["1", "3"]
}
"""

@Test func decodeQuoteAdditionalFields() async throws {
	let quote = try JSONDecoder().decode(DolibarrQuote.self, from: Data(signedQuoteJSON.utf8))

	#expect(quote.refExt == "CRM-1234")
	#expect(quote.dateSignature == 1796342400)
	#expect(quote.dateSigned == Date(timeIntervalSince1970: 1796342400))
	#expect(quote.dateClose == 1796342400)
	#expect(quote.dateClosed == Date(timeIntervalSince1970: 1796342400))
	#expect(quote.userCloseId == "3")
	#expect(quote.depositPercent == "30")
	#expect(quote.depositPercentValue == 30)
	#expect(quote.bankAccountId == "4")
	#expect(quote.warehouseId == "6")
	#expect(quote.incotermsId == "4")
	#expect(quote.incotermsLocation == "Le Havre")
	#expect(quote.incotermsLabel == "Free On Board")
	#expect(quote.multicurrencyRate == "1.08000000")
	#expect(quote.multicurrencyRateValue == 1.08)
	#expect(quote.multicurrencyTotalExclTax == "1080.00000000")
	#expect(quote.multicurrencyTotalExclTaxValue == 1080)
	#expect(quote.multicurrencyTotalTaxValue == 216)
	#expect(quote.multicurrencyTotalInclTaxValue == 1296)
	#expect(quote.externalContactIds == ["12"])
	#expect(quote.internalContactIds == ["1", "3"])
}

/// Dolibarr can return numbers where it usually returns strings, and `""` or `null` for unset values
@Test func decodeQuoteNumbersAndUnsetValues() async throws {
	let json = """
	{
	  "id": 43,
	  "ref": "PR2612-0043",
	  "socid": 5,
	  "statut": 0,
	  "lines": [],
	  "total_ht": 0,
	  "total_tva": 0,
	  "total_ttc": 0,
	  "datep": "1796083200",
	  "datev": 0,
	  "fin_validite": "",
	  "delivery_date": "0",
	  "date_signature": 0,
	  "date_cloture": null,
	  "user_author_id": 1,
	  "user_closing_id": "0",
	  "mode_reglement_id": 2,
	  "cond_reglement_id": 8,
	  "deposit_percent": null,
	  "fk_account": null,
	  "availability_id": 1,
	  "shipping_method_id": 2,
	  "warehouse_id": 0,
	  "fk_incoterms": "0",
	  "location_incoterms": "",
	  "label_incoterms": null,
	  "demand_reason_id": 1,
	  "multicurrency_tx": 1,
	  "multicurrency_total_ht": 0,
	  "ref_ext": "",
	  "contacts_ids": [12],
	  "contacts_ids_internal": [1]
	}
	"""
	let quote = try JSONDecoder().decode(DolibarrQuote.self, from: Data(json.utf8))

	#expect(quote.id == "43")
	#expect(quote.thirdPartyId == "5")
	#expect(quote.statusCode == "0")
	#expect(quote.totalExclTax == "0")
	#expect(quote.dateP == 1796083200)
	#expect(quote.dateV == nil)
	#expect(quote.validityEndDate == nil)
	#expect(quote.deliveryDate == nil)
	#expect(quote.userAuthorId == "1")
	#expect(quote.paymentMethodId == "2")
	#expect(quote.paymentTermsId == "8")
	#expect(quote.availabilityId == "1")
	#expect(quote.shippingMethodId == "2")
	#expect(quote.sourceReasonId == "1")
	#expect(quote.refExt == nil)
	#expect(quote.dateSignature == nil)
	#expect(quote.dateClose == nil)
	#expect(quote.userCloseId == nil)
	#expect(quote.depositPercent == nil)
	#expect(quote.bankAccountId == nil)
	#expect(quote.warehouseId == nil)
	#expect(quote.incotermsId == nil)
	#expect(quote.incotermsLocation == nil)
	#expect(quote.incotermsLabel == nil)
	#expect(quote.multicurrencyRate == "1")
	#expect(quote.multicurrencyRateValue == 1)
	#expect(quote.multicurrencyTotalExclTaxValue == 0)
	#expect(quote.multicurrencyTotalTax == nil)
	#expect(quote.externalContactIds == ["12"])
	#expect(quote.internalContactIds == ["1"])
}

/// The fields Dolibarr saves are encoded, the ones it sets itself are not
@Test func encodeQuoteAdditionalFields() async throws {
	let quote = try JSONDecoder().decode(DolibarrQuote.self, from: Data(signedQuoteJSON.utf8))

	let data = try JSONEncoder().encode(quote)
	let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
	#expect(object["ref_ext"] as? String == "CRM-1234")
	#expect(object["deposit_percent"] as? String == "30")
	#expect(object["fk_account"] as? String == "4")
	#expect(object["warehouse_id"] as? String == "6")
	#expect(object["fk_incoterms"] as? String == "4")
	#expect(object["location_incoterms"] as? String == "Le Havre")
	#expect(object["multicurrency_tx"] as? String == "1.08000000")
	for key in [
		"date_signature", "date_cloture", "user_closing_id", "label_incoterms",
		"multicurrency_total_ht", "multicurrency_total_tva", "multicurrency_total_ttc",
		"contacts_ids", "contacts_ids_internal"
	] {
		#expect(object[key] == nil, "\(key) should not be encoded")
	}
}

@Test func newQuoteDoesNotEncodeUnsetAdditionalFields() async throws {
	let data = try JSONEncoder().encode(DolibarrQuote(thirdPartyId: "5"))
	let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
	for key in ["ref_ext", "deposit_percent", "fk_account", "warehouse_id", "fk_incoterms", "location_incoterms", "multicurrency_tx"] {
		#expect(object[key] == nil, "\(key) should not be encoded")
	}
}

@Test func quoteCopyAndEqualityIncludeAdditionalFields() async throws {
	let quote = try JSONDecoder().decode(DolibarrQuote.self, from: Data(signedQuoteJSON.utf8))
	let copy = DolibarrQuote(copying: quote)
	#expect(copy == quote)
	#expect(copy.hashValue == quote.hashValue)
	#expect(copy.internalContactIds == ["1", "3"])

	copy.warehouseId = "7"
	#expect(copy != quote)

	let target = DolibarrQuote()
	target.copy(quote)
	#expect(target == quote)
	#expect(target.multicurrencyTotalInclTax == "1296.00000000")
}

/// The third party ID and the ref of a commercial transaction decode from a number
@Test func decodeCommercialTransactionThirdPartyIdAndRefFromNumbers() async throws {
	let json = """
	{ "id": 7, "ref": 1001, "socid": 5, "statut": "1", "date": 1796083200, "lines": [], "total_ht": "0", "total_tva": "0", "total_ttc": "0" }
	"""
	let order = try JSONDecoder().decode(DolibarrOrder.self, from: Data(json.utf8))
	#expect(order.thirdPartyId == "5")
	#expect(order.ref == "1001")
}

@Test func decodeNonEmptyStringIfPresent() async throws {
	struct Value: Decodable {
		let text: String?
		let number: String?
		let empty: String?
		let null: String?
		let missing: String?

		enum CodingKeys: String, CodingKey {
			case text, number, empty, null, missing
		}

		init(from decoder: any Decoder) throws {
			let container = try decoder.container(keyedBy: CodingKeys.self)
			text = try container.decodeNonEmptyStringIfPresent(forKey: .text)
			number = try container.decodeNonEmptyStringIfPresent(forKey: .number)
			empty = try container.decodeNonEmptyStringIfPresent(forKey: .empty)
			null = try container.decodeNonEmptyStringIfPresent(forKey: .null)
			missing = try container.decodeNonEmptyStringIfPresent(forKey: .missing)
		}
	}
	let json = """
	{ "text": "Le Havre", "number": 30, "empty": "", "null": null }
	"""
	let value = try JSONDecoder().decode(Value.self, from: Data(json.utf8))
	#expect(value.text == "Le Havre")
	#expect(value.number == "30")
	#expect(value.empty == nil)
	#expect(value.null == nil)
	#expect(value.missing == nil)
}

/// A quote without a date decodes with a zero date, which isn't encoded
@Test func quoteDecodesMissingOrZeroDateAsZero() async throws {
	for datep in ["", "\"datep\": 0,", "\"datep\": null,"] {
		let json = """
		{ "id": "44", "ref": "(PROV44)", "socid": "5", "statut": "0", \(datep) "user_author_id": "1", "lines": [], "total_ht": "0", "total_tva": "0", "total_ttc": "0" }
		"""
		let quote = try JSONDecoder().decode(DolibarrQuote.self, from: Data(json.utf8))
		#expect(quote.dateP == 0)

		let data = try JSONEncoder().encode(quote)
		let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
		#expect(object["datep"] == nil)
	}
}

// MARK: - Quote lines

/// A service line as returned in `GET /proposals/{id}` on Dolibarr develop, in a quote in another currency
private let quoteLineJSON = """
{
  "id": "421",
  "fk_propal": "42",
  "fk_parent_line": "420",
  "label": "Yearly support",
  "desc": "Support, business hours",
  "description": "Support, business hours",
  "qty": "2",
  "vat_src_code": "NPR",
  "tva_tx": "20.0000",
  "localtax1_tx": "5.2000",
  "localtax2_tx": "-19.0000",
  "localtax1_type": "1",
  "localtax2_type": "5",
  "subprice": "100.00000000",
  "subprice_ttc": "0.00000000",
  "fk_remise_except": "9",
  "remise_percent": "10",
  "info_bits": "1",
  "total_ht": "180.00000000",
  "total_tva": "36.00000000",
  "total_localtax1": "9.36000000",
  "total_localtax2": "-34.20000000",
  "total_ttc": "191.16000000",
  "fk_fournprice": "15",
  "pa_ht": "60.00000000",
  "marge_tx": 50,
  "marque_tx": 33.5,
  "special_code": "0",
  "rang": "1",
  "fk_product": "7",
  "product_ref": "SUP",
  "product_label": "Support",
  "product_desc": "Support contract",
  "product_barcode": "3760000000017",
  "product_type": "1",
  "fk_unit": "3",
  "date_start": 1796083200,
  "date_end": "1798761600",
  "multicurrency_subprice": "108.00000000",
  "multicurrency_total_ht": "194.40000000",
  "multicurrency_total_tva": "38.88000000",
  "multicurrency_total_ttc": "206.45000000",
  "array_options": []
}
"""

/// The keys of quote line properties that Dolibarr computes, never encoded
private let quoteLineReadOnlyKeys = [
	"localtax1_type", "localtax2_type", "total_localtax1", "total_localtax2",
	"multicurrency_total_ht", "multicurrency_total_tva", "multicurrency_total_ttc",
	"marge_tx", "marque_tx", "product_desc", "product_barcode"
]

@Test func decodeQuoteLineAdditionalFields() async throws {
	let line = try JSONDecoder().decode(DolibarrQuoteLine.self, from: Data(quoteLineJSON.utf8))
	#expect(line.quoteId == "42")
	#expect(line.label == "Yearly support")
	#expect(line.productTypeCode == "1")
	#expect(line.productType == .service)
	#expect(line.dateStart == 1796083200)
	#expect(line.dateEnd == 1798761600)
	#expect(line.dateStarted == Date(timeIntervalSince1970: 1796083200))
	#expect(line.dateEnded == Date(timeIntervalSince1970: 1798761600))
	#expect(line.parentLineId == "420")
	#expect(line.unitId == "3")
	#expect(line.taxCode == "NPR")
	#expect(line.isTaxNPR)
	#expect(line.localTax1RateValue == 5.2)
	#expect(line.localTax2RateValue == -19)
	#expect(line.discountId == "9")
	#expect(line.buyPriceExclTaxValue == 60)
	#expect(line.supplierPriceId == "15")
	#expect(line.multicurrencyUnitPriceExclTaxValue == 108)
	#expect(line.localTax1Type == "1")
	#expect(line.localTax2Type == "5")
	#expect(line.totalLocalTax1Value == 9.36)
	#expect(line.totalLocalTax2Value == -34.2)
	#expect(line.multicurrencyTotalExclTaxValue == 194.4)
	#expect(line.multicurrencyTotalTaxValue == 38.88)
	#expect(line.multicurrencyTotalInclTaxValue == 206.45)
	#expect(line.marginRateValue == 50)
	#expect(line.markRateValue == 33.5)
	#expect(line.productDescription == "Support contract")
	#expect(line.productBarcode == "3760000000017")
}

@Test func encodeQuoteLineAdditionalFields() async throws {
	let line = try JSONDecoder().decode(DolibarrQuoteLine.self, from: Data(quoteLineJSON.utf8))
	let data = try JSONEncoder().encode(line)
	let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
	let strings = [
		"label": "Yearly support", "product_type": "1", "fk_parent_line": "420", "fk_unit": "3", "vat_src_code": "NPR",
		"localtax1_tx": "5.2000", "localtax2_tx": "-19.0000", "info_bits": "1", "fk_remise_except": "9",
		"pa_ht": "60.00000000", "fk_fournprice": "15", "multicurrency_subprice": "108.00000000"
	]
	for (key, value) in strings {
		#expect(object[key] as? String == value, "\(key)")
	}
	#expect(object["date_start"] as? Int == 1796083200)
	#expect(object["date_end"] as? Int == 1798761600)
	for key in quoteLineReadOnlyKeys {
		#expect(object[key] == nil, "\(key)")
	}
}

/// A free line has `null`, empty or zero values for what it doesn't use
@Test func decodeQuoteLineNumbersAndUnsetValues() async throws {
	let json = """
	{
	  "id": "422", "fk_propal": 42, "fk_parent_line": null, "label": null, "desc": "Free line", "qty": 1, "vat_src_code": "",
	  "tva_tx": 20, "subprice": 10, "remise_percent": 0, "total_ht": 10, "total_tva": 2, "total_ttc": 12, "info_bits": 0,
	  "fk_remise_except": null, "fk_fournprice": "0", "pa_ht": 0, "marge_tx": "", "marque_tx": 100, "product_type": 0,
	  "fk_unit": 0, "date_start": "", "date_end": 0, "product_desc": null
	}
	"""
	let line = try JSONDecoder().decode(DolibarrQuoteLine.self, from: Data(json.utf8))
	#expect(line.quoteId == "42")
	#expect(line.productType == .product)
	#expect(!line.isTaxNPR)
	#expect(line.buyPriceExclTaxValue == 0)
	#expect(line.markRateValue == 100)
	#expect(line.marginRate == nil)
	#expect(line.parentLineId == nil)
	#expect(line.label == nil)
	#expect(line.taxCode == nil)
	#expect(line.discountId == nil)
	#expect(line.supplierPriceId == nil)
	#expect(line.unitId == nil)
	#expect(line.dateStart == nil)
	#expect(line.dateEnd == nil)
	#expect(line.localTax1Rate == nil)
	#expect(line.productDescription == nil)
}

/// Unset fields aren't sent, while empty strings and zero dates are, to clear them when updating a line
@Test func encodeQuoteLineUnsetAndClearedFields() async throws {
	func encoded(_ line: DolibarrQuoteLine) throws -> [String: Any] {
		try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(line)) as? [String: Any])
	}
	let unset = try encoded(DolibarrQuoteLine(quoteId: "42"))
	for key in ["label", "product_type", "date_start", "date_end", "fk_parent_line", "fk_unit", "pa_ht", "multicurrency_subprice"] {
		#expect(unset[key] == nil, "\(key)")
	}

	let line = DolibarrQuoteLine(quoteId: "42", label: "", dateStart: 0, dateEnd: 0, unitId: "")
	let cleared = try encoded(line)
	#expect(cleared["label"] as? String == "")
	#expect(cleared["fk_unit"] as? String == "")
	#expect(cleared["date_start"] as? Int == 0)
	#expect(cleared["date_end"] as? Int == 0)
	#expect(line.dateStarted == nil)
	#expect(line.dateEnded == nil)
}

@Test func quoteLineCopyAndEqualityIncludeAdditionalFields() async throws {
	let line = try JSONDecoder().decode(DolibarrQuoteLine.self, from: Data(quoteLineJSON.utf8))
	let copy = DolibarrQuoteLine(copying: line)
	#expect(copy == line)
	#expect(copy.hashValue == line.hashValue)

	let target = DolibarrQuoteLine()
	target.copy(line)
	#expect(target == line)

	let stringFields: [ReferenceWritableKeyPath<DolibarrQuoteLine, String?>] = [
		\.label, \.productTypeCode, \.parentLineId, \.unitId, \.taxCode, \.localTax1Rate, \.localTax2Rate, \.infoBits,
		\.discountId, \.buyPriceExclTax, \.supplierPriceId, \.multicurrencyUnitPriceExclTax, \.localTax1Type, \.localTax2Type,
		\.totalLocalTax1, \.totalLocalTax2, \.multicurrencyTotalExclTax, \.multicurrencyTotalTax,
		\.multicurrencyTotalInclTax, \.marginRate, \.markRate, \.productDescription, \.productBarcode
	]
	for field in stringFields {
		let edited = DolibarrQuoteLine(copying: line)
		#expect(edited[keyPath: field] != nil)
		edited[keyPath: field] = nil
		#expect(edited != line)
	}
	for field in [\DolibarrQuoteLine.dateStart, \DolibarrQuoteLine.dateEnd] {
		let edited = DolibarrQuoteLine(copying: line)
		edited[keyPath: field] = nil
		#expect(edited != line)
	}
}

// MARK: - Commercial transaction lines

/// Encodes a value as a JSON object
private func encodedObject(_ value: some Encodable) throws -> [String: Any] {
	try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(value)) as? [String: Any])
}

/// ``quoteLineJSON`` as a line of another object, with its parent ID under the given key
private func lineData(parentKey: String) -> Data {
	Data(quoteLineJSON.replacingOccurrences(of: "\"fk_propal\"", with: "\"\(parentKey)\"").utf8)
}

/// Checks the fields shared by all commercial transaction lines: decoded, sent back except the read-only ones, copied and compared
private func checkSharedLineFields<Line: CommonCommercialTransactionObjectLine>(_ type: Line.Type, parentKey: String) throws {
	let line = try JSONDecoder().decode(type, from: lineData(parentKey: parentKey))
	#expect(line.productType == .service)
	#expect(line.dateStarted == Date(timeIntervalSince1970: 1796083200))
	#expect(line.dateEnded == Date(timeIntervalSince1970: 1798761600))
	#expect(line.unitId == "3")
	#expect(line.taxCode == "NPR")
	#expect(line.isTaxNPR)
	#expect(line.localTax1RateValue == 5.2)
	#expect(line.localTax2RateValue == -19)
	#expect(line.multicurrencyUnitPriceExclTaxValue == 108)
	#expect(line.localTax1Type == "1")
	#expect(line.localTax2Type == "5")
	#expect(line.totalLocalTax1Value == 9.36)
	#expect(line.totalLocalTax2Value == -34.2)
	#expect(line.multicurrencyTotalExclTaxValue == 194.4)
	#expect(line.multicurrencyTotalTaxValue == 38.88)
	#expect(line.multicurrencyTotalInclTaxValue == 206.45)
	#expect(line.productDescription == "Support contract")
	#expect(line.productBarcode == "3760000000017")

	let body = try encodedObject(line)
	let strings = [
		"product_type": "1", "fk_unit": "3", "vat_src_code": "NPR",
		"localtax1_tx": "5.2000", "localtax2_tx": "-19.0000", "info_bits": "1"
	]
	for (key, value) in strings {
		#expect(body[key] as? String == value, "\(type) \(key)")
	}
	#expect(body["date_start"] as? Int == 1796083200)
	#expect(body["date_end"] as? Int == 1798761600)
	for key in quoteLineReadOnlyKeys {
		#expect(body[key] == nil, "\(type) \(key)")
	}

	// Only quote lines send the unit price in the transaction currency, and clear a date with a zero
	let isQuoteLine = type == DolibarrQuoteLine.self
	#expect((body["multicurrency_subprice"] != nil) == isQuoteLine, "\(type)")
	line.dateStart = 0
	line.dateEnd = 0
	let cleared = try encodedObject(line)
	#expect((cleared["date_start"] != nil) == isQuoteLine, "\(type)")
	#expect((cleared["date_end"] != nil) == isQuoteLine, "\(type)")
}

@Test func commercialTransactionLinesShareFields() async throws {
	try checkSharedLineFields(DolibarrQuoteLine.self, parentKey: "fk_propal")
	try checkSharedLineFields(DolibarrOrderLine.self, parentKey: "fk_commande")
	try checkSharedLineFields(DolibarrInvoiceLine.self, parentKey: "fk_facture")
	try checkSharedLineFields(DolibarrContractLine.self, parentKey: "fk_contrat")
	try checkSharedLineFields(DolibarrSupplierInvoiceLine.self, parentKey: "fk_facture_fourn")
	try checkSharedLineFields(DolibarrSupplierOrderLine.self, parentKey: "fk_commande")
}

/// Dolibarr clears the fields missing from the body when updating an order or invoice line, so they have to be sent back
@Test func orderAndInvoiceLinesKeepCustomerFields() async throws {
	let orderLine = try JSONDecoder().decode(DolibarrOrderLine.self, from: lineData(parentKey: "fk_commande"))
	let invoiceLine = try JSONDecoder().decode(DolibarrInvoiceLine.self, from: lineData(parentKey: "fk_facture"))
	let lines: [CommonCustomerCommercialTransactionObjectLine] = [orderLine, invoiceLine]
	for line in lines {
		#expect(line.label == "Yearly support")
		#expect(line.parentLineId == "420")
		#expect(line.discountId == "9")
		#expect(line.buyPriceExclTaxValue == 60)
		#expect(line.supplierPriceId == "15")
		#expect(line.marginRateValue == 50)
		#expect(line.markRateValue == 33.5)

		let body = try encodedObject(line)
		#expect(body["label"] as? String == "Yearly support")
		#expect(body["fk_parent_line"] as? String == "420")
		#expect(body["fk_remise_except"] as? String == "9")
		#expect(body["pa_ht"] as? String == "60.00000000")
		#expect(body["fk_fournprice"] as? String == "15")
	}

	let orderCopy = DolibarrOrderLine(copying: orderLine)
	#expect(orderCopy == orderLine)
	orderCopy.label = nil
	#expect(orderCopy != orderLine)
	let invoiceTarget = DolibarrInvoiceLine()
	invoiceTarget.copy(invoiceLine)
	#expect(invoiceTarget == invoiceLine)
	invoiceTarget.unitId = nil
	#expect(invoiceTarget != invoiceLine)
}

/// Dolibarr clears a missing external reference, and resets a missing situation progress to 100, when updating a line
@Test func orderAndInvoiceLinesKeepReferenceAndProgress() async throws {
	let extra = "\"ref_ext\": \"ERP-7\", \"situation_percent\": 30, \"label\""
	func data(_ parentKey: String) -> Data {
		Data(quoteLineJSON
			.replacingOccurrences(of: "\"fk_propal\"", with: "\"\(parentKey)\"")
			.replacingOccurrences(of: "\"label\"", with: extra).utf8)
	}
	let orderLine = try JSONDecoder().decode(DolibarrOrderLine.self, from: data("fk_commande"))
	#expect(orderLine.refExt == "ERP-7")
	#expect(try encodedObject(orderLine)["ref_ext"] as? String == "ERP-7")
	let orderCopy = DolibarrOrderLine(copying: orderLine)
	#expect(orderCopy == orderLine)
	orderCopy.refExt = nil
	#expect(orderCopy != orderLine)
	#expect(try encodedObject(orderCopy)["ref_ext"] == nil)

	let invoiceLine = try JSONDecoder().decode(DolibarrInvoiceLine.self, from: data("fk_facture"))
	#expect(invoiceLine.refExt == "ERP-7")
	#expect(invoiceLine.situationPercentValue == 30)
	let body = try encodedObject(invoiceLine)
	#expect(body["ref_ext"] as? String == "ERP-7")
	#expect(body["situation_percent"] as? String == "30")
	for field in [\DolibarrInvoiceLine.refExt, \DolibarrInvoiceLine.situationPercent] {
		let target = DolibarrInvoiceLine()
		target.copy(invoiceLine)
		#expect(target == invoiceLine)
		target[keyPath: field] = nil
		#expect(target != invoiceLine)
	}

	#expect(DolibarrOrderLine(refExt: "A").refExt == "A")
	#expect(DolibarrInvoiceLine(refExt: "A", situationPercent: "0").situationPercentValue == 0)
}

/// The initializers pass the inherited fields up
@Test func lineInitializersSetInheritedFields() async throws {
	let quoteLine = DolibarrQuoteLine(quoteId: "1", label: "A", dateStart: 10, unitId: "3", buyPriceExclTax: "5", productBarcode: "B")
	#expect(quoteLine.label == "A")
	#expect(quoteLine.dateStart == 10)
	#expect(quoteLine.unitId == "3")
	#expect(quoteLine.buyPriceExclTax == "5")
	#expect(quoteLine.productBarcode == "B")
	let contractLine = DolibarrContractLine(contractId: "1", dateStart: 10, dateEnd: 20, unitId: "3", taxCode: "C")
	#expect(contractLine.dateStart == 10)
	#expect(contractLine.dateEnd == 20)
	#expect(contractLine.unitId == "3")
	#expect(contractLine.taxCode == "C")
	let supplierLine = DolibarrSupplierInvoiceLine(productTypeCode: "1", dateStart: 10, dateEnd: 20, infoBits: "1")
	#expect(supplierLine.productType == .service)
	#expect(supplierLine.dateEnd == 20)
	#expect(supplierLine.isTaxNPR)
}

@Test func contractInitializerSetsReferenceAndRate() {
	let contract = DolibarrContract(refExt: "ERP-1", multicurrencyRate: "1.08")
	#expect(contract.refExt == "ERP-1")
	#expect(contract.multicurrencyRateValue == 1.08)
}

private let sharedTransactionFieldsJSON = """
{
	"id": "1", "socid": "2", "ref": "FA2612-0001", "status": "1", "date": 1766361600,
	"type": "0", "paye": "0", "lines": [], "ref_ext": "ERP-1", "multicurrency_code": "USD",
	"multicurrency_tx": "1.08000000", "multicurrency_total_ht": "108.00000000",
	"multicurrency_total_tva": "21.60000000", "multicurrency_total_ttc": "129.60000000",
	"total_localtax1": "1.50000000", "total_localtax2": 0,
	"fk_incoterms": "4", "location_incoterms": "Lyon", "label_incoterms": "FOB"
}
"""

@Test func decodeSharedCommercialTransactionFields() throws {
	let invoice = try JSONDecoder().decode(DolibarrInvoice.self, from: Data(sharedTransactionFieldsJSON.utf8))
	#expect(invoice.refExt == "ERP-1")
	#expect(DolibarrInvoice(refExt: "ERP-1").refExt == "ERP-1")
	#expect(invoice.multicurrencyRateValue == 1.08)
	#expect(invoice.multicurrencyTotalExclTaxValue == 108)
	#expect(invoice.multicurrencyTotalTaxValue == 21.6)
	#expect(invoice.multicurrencyTotalInclTaxValue == 129.6)
	#expect(invoice.totalLocalTax1Value == 1.5)
	#expect(invoice.totalLocalTax2Value == 0)
	#expect(invoice.incotermsId == "4")
	#expect(invoice.incotermsLocation == "Lyon")
	#expect(invoice.incotermsLabel == "FOB")

	let copy = DolibarrInvoice(copying: invoice)
	#expect(copy == invoice)
	#expect(copy.hashValue == invoice.hashValue)
	copy.multicurrencyTotalInclTax = "1"
	#expect(copy != invoice)
	copy.copy(invoice)
	#expect(copy == invoice)
}

@Test func encodeSharedCommercialTransactionFieldsOnlyWhereWritten() throws {
	func sharedKeys<T: CommonCommercialTransactionObject>(_ type: T.Type) throws -> Set<String> {
		let object = try JSONDecoder().decode(type, from: Data(sharedTransactionFieldsJSON.utf8))
		let json = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(object)) as? [String: Any])
		return Set(json.keys).intersection([
			"ref_ext", "multicurrency_tx", "multicurrency_total_ht", "multicurrency_total_tva", "multicurrency_total_ttc",
			"total_localtax1", "total_localtax2", "fk_incoterms", "location_incoterms", "label_incoterms"
		])
	}
	// Dolibarr keeps the rate it receives when creating an invoice, so a decoded one must not be sent back
	#expect(try sharedKeys(DolibarrInvoice.self) == ["ref_ext"])
	#expect(try sharedKeys(DolibarrContract.self) == ["ref_ext", "multicurrency_tx"])
	#expect(try sharedKeys(DolibarrShipment.self) == ["fk_incoterms", "location_incoterms"])
	let written: Set<String> = ["ref_ext", "multicurrency_tx", "fk_incoterms", "location_incoterms"]
	#expect(try sharedKeys(DolibarrOrder.self) == written)
	#expect(try sharedKeys(DolibarrSupplierOrder.self) == written)
	#expect(try sharedKeys(DolibarrSupplierInvoice.self) == written)
}

private func documentJSON(_ value: String) -> Data {
	let fields = "\"model_pdf\": \(value), \"last_main_doc\": \(value)"
	return Data("""
	{ "id": "1", "socid": "2", "user_author_id": "1", "ref": "D1", "status": "1", "date": 1766361600, "type": "0", "paye": "0", "lines": [], \(fields) }
	""".utf8)
}

@Test func decodeAndCompareSharedDocumentFields() throws {
	func check<T: CommonCommercialTransactionObject>(_ type: T.Type, copying: (T) -> T) throws {
		let object = try JSONDecoder().decode(type, from: documentJSON("\"a/b.pdf\""))
		#expect(object.pdfModel == "a/b.pdf")
		#expect(object.lastMainDoc == "a/b.pdf")

		for field in [\CommonCommercialTransactionObject.pdfModel, \CommonCommercialTransactionObject.lastMainDoc] {
			let copy = copying(object)
			#expect(copy == object)
			#expect(copy.hashValue == object.hashValue)
			copy[keyPath: field] = "other"
			#expect(copy != object)
			copy.copy(object)
			#expect(copy == object)
		}

		let unset = try JSONDecoder().decode(type, from: documentJSON("null"))
		#expect(unset.pdfModel == nil)
		#expect(unset.lastMainDoc == nil)
		// Previously only accepted by shipments
		let number = try JSONDecoder().decode(type, from: documentJSON("12"))
		#expect(number.pdfModel == "12")
		#expect(number.lastMainDoc == "12")
	}
	try check(DolibarrQuote.self, copying: DolibarrQuote.init(copying:))
	try check(DolibarrOrder.self, copying: DolibarrOrder.init(copying:))
	try check(DolibarrInvoice.self, copying: DolibarrInvoice.init(copying:))
	try check(DolibarrContract.self, copying: DolibarrContract.init(copying:))
	try check(DolibarrShipment.self, copying: DolibarrShipment.init(copying:))
	try check(DolibarrSupplierOrder.self, copying: DolibarrSupplierOrder.init(copying:))
	try check(DolibarrSupplierInvoice.self, copying: DolibarrSupplierInvoice.init(copying:))
}

@Test func encodeSharedDocumentFields() throws {
	func documentFields(_ object: CommonCommercialTransactionObject) throws -> [String: String] {
		let json = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(object)) as? [String: Any])
		return json.filter { ["model_pdf", "last_main_doc"].contains($0.key) }.compactMapValues { $0 as? String }
	}
	func roundTrip<T: CommonCommercialTransactionObject>(_ type: T.Type, _ value: String) throws -> [String: String] {
		try documentFields(JSONDecoder().decode(type, from: documentJSON(value)))
	}
	func checkBothEncoded<T: CommonCommercialTransactionObject>(_ type: T.Type) throws {
		#expect(try roundTrip(type, "\"a/b.pdf\"") == ["model_pdf": "a/b.pdf", "last_main_doc": "a/b.pdf"])
		// An empty string is sent back as received
		#expect(try roundTrip(type, "\"\"") == ["model_pdf": "", "last_main_doc": ""])
		#expect(try roundTrip(type, "null").isEmpty)
	}
	try checkBothEncoded(DolibarrQuote.self)
	try checkBothEncoded(DolibarrOrder.self)
	try checkBothEncoded(DolibarrInvoice.self)
	try checkBothEncoded(DolibarrContract.self)
	try checkBothEncoded(DolibarrSupplierOrder.self)
	try checkBothEncoded(DolibarrSupplierInvoice.self)

	// The last main document of a shipment is read-only, and its empty strings decode as unset
	#expect(try roundTrip(DolibarrShipment.self, "\"a/b.pdf\"") == ["model_pdf": "a/b.pdf"])
	#expect(try roundTrip(DolibarrShipment.self, "\"\"").isEmpty)
	#expect(try roundTrip(DolibarrShipment.self, "null").isEmpty)
	// An empty model set by the caller is still sent
	#expect(try documentFields(DolibarrShipment(pdfModel: "", lastMainDoc: "")) == ["model_pdf": ""])
}

// MARK: - Payment details

/// A document with the keys every commercial document needs, and the given payment IDs
private func paymentDetailsData(method: String, terms: String, account: String) -> Data {
	Data("""
	{
		"id": "1", "socid": "2", "ref": "DOC-1", "status": "1", "date": 1766361600, "datep": 1766361600, "user_author_id": "3",
		"type": "0", "paye": "0", "lines": [],
		"mode_reglement_id": \(method), "mode_reglement_code": "VIR",
		"cond_reglement_id": \(terms), "cond_reglement_code": "30D", "fk_account": \(account)
	}
	""".utf8)
}

private let payableTypes: [CommonPayableCommercialTransactionObject.Type] = [
	DolibarrQuote.self, DolibarrOrder.self, DolibarrInvoice.self, DolibarrSupplierOrder.self, DolibarrSupplierInvoice.self
]

@Test func decodePaymentDetailsAsStringsOrNumbers() throws {
	for type in payableTypes {
		for data in [
			paymentDetailsData(method: "\"2\"", terms: "\"7\"", account: "\"4\""),
			paymentDetailsData(method: "2", terms: "7", account: "4")
		] {
			let object = try JSONDecoder().decode(type, from: data)
			#expect(object.paymentMethodId == "2", "\(type)")
			#expect(object.paymentTermsId == "7", "\(type)")
			#expect(object.bankAccountId == "4", "\(type)")
			#expect(object.paymentMethodCode == "VIR", "\(type)")
			#expect(object.paymentTermsCode == "30D", "\(type)")

			let body = try encodedObject(object)
			#expect(body["mode_reglement_id"] as? String == "2", "\(type)")
			#expect(body["cond_reglement_id"] as? String == "7", "\(type)")
			#expect(body["fk_account"] as? String == "4", "\(type)")
			#expect(body["mode_reglement_code"] == nil, "\(type)")
			#expect(body["cond_reglement_code"] == nil, "\(type)")
		}

		let unset = try JSONDecoder().decode(type, from: paymentDetailsData(method: "null", terms: "null", account: "null"))
		#expect(unset.paymentMethodId == nil, "\(type)")
		#expect(unset.paymentTermsId == nil, "\(type)")
		#expect(unset.bankAccountId == nil, "\(type)")
	}
}

/// Dolibarr clears the payment method and terms of an invoice sent as empty strings. The same value makes the update
/// of a quote (v20) or an order (up to v23) fail, so only invoices send it. `"0"` clears them on every object
@Test func encodeEmptyPaymentDetailsOnlyForInvoices() throws {
	let keys = ["mode_reglement_id", "cond_reglement_id", "fk_account"]
	for type in payableTypes {
		let object = try JSONDecoder().decode(type, from: paymentDetailsData(method: "\"2\"", terms: "\"7\"", account: "\"4\""))
		let sendsEmptyValues = object is DolibarrInvoice || object is DolibarrSupplierInvoice
		for (value, expected) in [("", sendsEmptyValues ? "" : nil), ("0", "0"), (nil, nil)] as [(String?, String?)] {
			object.paymentMethodId = value
			object.paymentTermsId = value
			object.bankAccountId = value
			let body = try encodedObject(object)
			for key in keys {
				#expect(body[key] as? String == expected, "\(type) \(key)")
			}
		}
	}
}

@Test func paymentDetailsAreCopiedAndCompared() throws {
	func check<T: CommonPayableCommercialTransactionObject>(_ type: T.Type, copying: (T) -> T, copy: (T, T) -> Void) throws {
		let original = try JSONDecoder().decode(type, from: paymentDetailsData(method: "\"2\"", terms: "\"7\"", account: "\"4\""))
		let copied = copying(original)
		#expect(copied == original, "\(type)")
		#expect(copied.hashValue == original.hashValue, "\(type)")
		let fields: [ReferenceWritableKeyPath<CommonPayableCommercialTransactionObject, String?>] = [
			\.paymentMethodId, \.paymentTermsId, \.bankAccountId, \.paymentMethodCode, \.paymentTermsCode
		]
		for field in fields {
			copied[keyPath: field] = "other"
			#expect(copied != original, "\(type)")
			copy(copied, original)
			#expect(copied == original, "\(type)")
		}
	}
	try check(DolibarrQuote.self, copying: { DolibarrQuote(copying: $0) }, copy: { $0.copy($1) })
	try check(DolibarrOrder.self, copying: { DolibarrOrder(copying: $0) }, copy: { $0.copy($1) })
	try check(DolibarrInvoice.self, copying: { DolibarrInvoice(copying: $0) }, copy: { $0.copy($1) })
	try check(DolibarrSupplierOrder.self, copying: { DolibarrSupplierOrder(copying: $0) }, copy: { $0.copy($1) })
	try check(DolibarrSupplierInvoice.self, copying: { DolibarrSupplierInvoice(copying: $0) }, copy: { $0.copy($1) })
}

@Test func paymentDetailsAreSetByInitializers() {
	let objects: [CommonPayableCommercialTransactionObject] = [
		DolibarrQuote(paymentMethodId: "2", paymentTermsId: "7", bankAccountId: "4"),
		DolibarrOrder(paymentMethodId: "2", paymentTermsId: "7", paymentMethodCode: "VIR", paymentTermsCode: "30D", bankAccountId: "4"),
		DolibarrInvoice(bankAccountId: "4", paymentMethodId: "2", paymentTermsId: "7"),
		DolibarrSupplierOrder(paymentMethodId: "2", paymentTermsId: "7", bankAccountId: "4", paymentMethodCode: "VIR", paymentTermsCode: "30D"),
		DolibarrSupplierInvoice(bankAccountId: "4", paymentMethodId: "2", paymentTermsId: "7", paymentMethodCode: "VIR", paymentTermsCode: "30D")
	]
	for object in objects {
		#expect(object.paymentMethodId == "2")
		#expect(object.paymentTermsId == "7")
		#expect(object.bankAccountId == "4")
		let hasCodes = !(object is DolibarrQuote || object is DolibarrInvoice)
		#expect(object.paymentMethodCode == (hasCodes ? "VIR" : nil))
		#expect(object.paymentTermsCode == (hasCodes ? "30D" : nil))
	}
}

// MARK: - Interventions

@Test func decodeInterventionFields() async throws {
	let json = """
	{
		"id": "12", "ref": "FI2612-0012", "socid": "5", "status": "9", "fk_contrat": "3", "fk_project": null,
		"model_pdf": "soleil", "signed_status": "2", "duration": "7200", "datec": 1796083200,
		"linkedObjectsIds": { "contrat": { "31": "3" } },
		"lines": [{ "id": "40", "fk_fichinter": "12", "desc": "Title", "duration": "1", "date": 1796083200, "rang": "1", "special_code": 81 }]
	}
	"""
	let intervention = try JSONDecoder().decode(DolibarrIntervention.self, from: Data(json.utf8))
	#expect(intervention.pdfModel == "soleil")
	#expect(intervention.signedStatusCode == "2")
	#expect(intervention.linkedObjectsIds == ["contrat": ["31": "3"]])
	#expect(intervention.status == .interventionCanceled)
	#expect(intervention.lines.first?.specialCode == "81")

	let target = DolibarrIntervention()
	target.copy(intervention)
	#expect(target == intervention)
	#expect(DolibarrIntervention(copying: intervention) == intervention)
	target.signedStatusCode = "0"
	#expect(target != intervention)

	let line = try #require(intervention.lines.first)
	let lineCopy = DolibarrInterventionLine(copying: line)
	#expect(lineCopy == line)
	lineCopy.specialCode = nil
	#expect(lineCopy != line)
}

@Test func encodeInterventionFields() async throws {
	let intervention = DolibarrIntervention(
		thirdPartyId: "5", pdfModel: "soleil", signedStatusCode: "2", linkedObjectsIds: ["contrat": ["31": "3"]]
	)
	let json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(intervention)) as? [String: Any])
	#expect(json["model_pdf"] as? String == "soleil")
	#expect(json["signed_status"] == nil)
	#expect(json["linkedObjectsIds"] == nil)

	let line = DolibarrInterventionLine(dateIntervene: 1796083200, specialCode: "81", arrayOptions: ["zone": .string("A")])
	let lineJSON = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(line)) as? [String: Any])
	#expect(lineJSON["date"] as? Int == 1796083200)
	#expect(lineJSON["special_code"] == nil)
	#expect(lineJSON["array_options"] as? [String: String] == ["zone": "A"])
}

/// Zero dates and IDs, numbers, empty dates and the empty array of an intervention without linked objects
@Test func interventionDecodesUnsetValuesAndNumbers() async throws {
	let json = """
	{
		"id": 12, "ref": 1001, "socid": 5, "status": 0, "fk_contrat": 0, "user_author_id": 1, "duration": 3600,
		"datec": "", "datem": "1796083200", "dateo": 0, "datee": "0", "datev": "", "datet": null,
		"model_pdf": "", "signed_status": null, "linkedObjectsIds": [],
		"lines": [
			{ "id": "40", "fk_fichinter": 12, "desc": null, "duration": 1800, "date": "" },
			{ "id": "41", "fk_fichinter": "12", "duration": "", "duree": "900", "date": 1796083200, "special_code": 0 }
		]
	}
	"""
	let intervention = try JSONDecoder().decode(DolibarrIntervention.self, from: Data(json.utf8))
	#expect(intervention.thirdPartyId == "5")
	#expect(intervention.ref == "1001")
	#expect(intervention.contractId == nil)
	#expect(intervention.userCreateId == "1")
	#expect(intervention.durationSeconds == "3600")
	#expect(intervention.dateCreate == nil)
	#expect(intervention.dateModify == 1796083200)
	#expect(intervention.dateStarted == nil)
	#expect(intervention.dateEnded == nil)
	#expect(intervention.dateValidate == nil)
	#expect(intervention.dateClosed == nil)
	#expect(intervention.pdfModel == nil)
	#expect(intervention.signedStatusCode == nil)
	#expect(intervention.linkedObjectsIds == nil)
	#expect(intervention.status == .draft)

	#expect(intervention.lines[0].dateIntervene == 0)
	#expect(intervention.lines[0].interventionId == "12")
	#expect(intervention.lines[0].durationSeconds == "1800")
	#expect(intervention.lines[1].durationSeconds == "900")
	#expect(intervention.lines[1].specialCode == nil)

	let lineJSON = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(intervention.lines[0])) as? [String: Any])
	#expect(lineJSON["date"] == nil)
}

/// Dolibarr computes the quantity from the duration, and never reads it
@Test func interventionLineQuantity() async throws {
	let json = """
	[
		{ "id": "40", "rang": "1", "fk_fichinter": "12", "duration": "5400", "date": 1796083200, "qty": 1.5 },
		{ "id": "41", "rang": "2", "fk_fichinter": "12", "duration": "7200", "date": 1796083200, "qty": 2 },
		{ "id": "42", "rang": "3", "fk_fichinter": "12", "duration": "0", "date": 1796083200, "qty": null }
	]
	"""
	let lines = try JSONDecoder().decode([DolibarrInterventionLine].self, from: Data(json.utf8))
	#expect(lines.map(\.quantity) == ["1.5", "2", nil])
	#expect(lines.map(\.quantityValue) == [1.5, 2, nil])
	#expect(DolibarrInterventionLine(quantity: "3").quantityValue == 3)

	let body = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(lines[0])) as? [String: Any])
	#expect(body["qty"] == nil)
	#expect(body["duration"] as? String == "5400")

	let copy = DolibarrInterventionLine(copying: lines[0])
	#expect(copy == lines[0])
	copy.quantity = nil
	#expect(copy != lines[0])
	copy.copy(lines[0])
	#expect(copy == lines[0])
	#expect(copy.hashValue == lines[0].hashValue)
}

/// Contacts are IDs by default, and dictionaries with `contact_list=0`
@Test func interventionDecodesContactIdsAndDictionaries() async throws {
	let json = """
	{
		"id": "12", "ref": "FI2612-0012", "socid": "5", "lines": [],
		"contacts_ids": ["7", 8], "contacts_ids_internal": [{ "id": "1", "code": "INTERVENING", "status": 4 }]
	}
	"""
	let intervention = try JSONDecoder().decode(DolibarrIntervention.self, from: Data(json.utf8))
	#expect(intervention.externalContactIds == [["id": .string("7")], ["id": .int(8)]])
	#expect(intervention.internalContactIds == [["id": .string("1"), "code": .string("INTERVENING"), "status": .int(4)]])

	let unset = """
	{ "id": "12", "ref": "FI2612-0012", "socid": "5", "lines": [], "contacts_ids": [], "contacts_ids_internal": null }
	"""
	let other = try JSONDecoder().decode(DolibarrIntervention.self, from: Data(unset.utf8))
	#expect(other.externalContactIds == [])
	#expect(other.internalContactIds == nil)
}

@Test func orderLineCustomerRefAndProductDetails() async throws {
	let json = """
	{
		"id": "81", "rang": "1", "fk_commande": "8", "fk_product": "38", "qty": "2", "tva_tx": "20.0000",
		"subprice": "100", "remise_percent": "0", "total_ht": "200", "total_tva": "40", "total_ttc": "240",
		"ref_customer": "PO-7-1", "product_tobatch": "1", "weight": 1.5, "weight_units": -3,
		"volume": "2", "volume_units": "0", "packaging": "6"
	}
	"""
	let line = try JSONDecoder().decode(DolibarrOrderLine.self, from: Data(json.utf8))
	#expect(line.customerRef == "PO-7-1")
	#expect(line.productToBatch == "1")
	#expect(line.weight == "1.5")
	#expect(line.weightUnits == "-3")
	#expect(line.volume == "2")
	#expect(line.volumeUnits == "0")
	#expect(line.packaging == "6")

	let body = try encodedObject(line)
	#expect(body["ref_customer"] as? String == "PO-7-1")
	for key in ["product_tobatch", "weight", "weight_units", "volume", "volume_units", "packaging"] {
		#expect(body[key] == nil, "\(key) should not be encoded")
	}

	let copy = DolibarrOrderLine(copying: line)
	#expect(copy == line)
	#expect(copy.hashValue == line.hashValue)
	let target = DolibarrOrderLine()
	target.copy(line)
	#expect(target == line)

	let fields = [
		\DolibarrOrderLine.customerRef, \.productToBatch, \.weight, \.weightUnits, \.volume, \.volumeUnits, \.packaging
	]
	for field in fields {
		let edited = DolibarrOrderLine(copying: line)
		edited[keyPath: field] = nil
		#expect(edited != line)
	}
}

@Test func orderLineDecodesUnsetCustomerRefAndProductDetailsAsNil() async throws {
	let json = """
	{
		"id": "82", "rang": "2", "fk_commande": "8", "fk_product": null, "qty": "1", "tva_tx": "0",
		"subprice": "10", "remise_percent": "0", "total_ht": "10", "total_tva": "0", "total_ttc": "10",
		"ref_customer": "", "product_tobatch": null, "weight": null, "volume": null
	}
	"""
	let line = try JSONDecoder().decode(DolibarrOrderLine.self, from: Data(json.utf8))
	#expect(line.customerRef == nil)
	#expect(line.productToBatch == nil)
	#expect(line.weight == nil)
	#expect(line.volume == nil)
	#expect(line.packaging == nil)
	#expect(try encodedObject(line)["ref_customer"] == nil)
}

@Test func supplierOrderLineParentPriceAndProductDetails() async throws {
	let json = """
	{
		"id": "91", "rang": "2", "fk_commande": "9", "fk_product": "38", "qty": "12", "tva_tx": "20.0000",
		"subprice": "10", "remise_percent": "0", "total_ht": "120", "total_tva": "24", "total_ttc": "144",
		"ref_fourn": "SUP-38", "fk_fournprice": 15, "fk_parent_line": "90", "product_tobatch": "1",
		"stockable_product": "1", "packaging": 6
	}
	"""
	let line = try JSONDecoder().decode(DolibarrSupplierOrderLine.self, from: Data(json.utf8))
	#expect(line.supplierPriceId == "15")
	#expect(line.parentLineId == "90")
	#expect(line.productToBatch == "1")
	#expect(line.stockableProduct == "1")
	#expect(line.packagingValue == 6)

	let body = try encodedObject(line)
	#expect(body["fk_prod_fourn_price"] as? String == "15")
	for key in ["fk_fournprice", "fk_parent_line", "product_tobatch", "stockable_product", "packaging"] {
		#expect(body[key] == nil, "\(key) should not be encoded")
	}

	let copy = DolibarrSupplierOrderLine(copying: line)
	#expect(copy == line)
	#expect(copy.hashValue == line.hashValue)
	let target = DolibarrSupplierOrderLine()
	target.copy(line)
	#expect(target == line)

	let fields = [
		\DolibarrSupplierOrderLine.supplierPriceId, \.parentLineId, \.productToBatch, \.stockableProduct, \.packaging
	]
	for field in fields {
		let edited = DolibarrSupplierOrderLine(copying: line)
		edited[keyPath: field] = nil
		#expect(edited != line)
	}
}

@Test func supplierOrderLineDecodesUnsetDetailsAsNil() async throws {
	let json = """
	{
		"id": "92", "rang": "1", "fk_commande": "9", "fk_product": null, "qty": "1", "tva_tx": "0",
		"subprice": "10", "remise_percent": "0", "total_ht": "10", "total_tva": "0", "total_ttc": "10",
		"fk_fournprice": null, "fk_parent_line": "0", "product_tobatch": null, "stockable_product": null
	}
	"""
	let line = try JSONDecoder().decode(DolibarrSupplierOrderLine.self, from: Data(json.utf8))
	#expect(line.supplierPriceId == nil)
	#expect(line.parentLineId == nil)
	#expect(line.productToBatch == nil)
	#expect(line.stockableProduct == nil)
	#expect(line.packaging == nil)
	#expect(line.packagingValue == nil)
	#expect(try encodedObject(line)["fk_prod_fourn_price"] == nil)
}

/// `PUT /supplierorders/{id}` clears the validation date and external reference missing from the body
@Test func supplierOrderSendsValidationDateAndExternalReference() async throws {
	let order = DolibarrSupplierOrder(dateValidation: 1793203902, refExt: "ERP-9", thirdPartyId: "2", id: "9")
	#expect(order.refExt == "ERP-9")
	let body = try encodedObject(order)
	#expect(body["date_validation"] as? Int == 1793203902)
	#expect(body["date_valid"] as? Int == 1793203902)
	#expect(body["ref_ext"] as? String == "ERP-9")

	let unset = try encodedObject(DolibarrSupplierOrder(thirdPartyId: "2"))
	#expect(unset["date_validation"] == nil)
	#expect(unset["ref_ext"] == nil)
}

// MARK: - Warehouse details

@Test func warehouseDetailsRoundTrip() async throws {
	// As returned by Dolibarr v23+, except the country code, which only older versions return
	let json = """
	{
		"id": "3", "label": "Main", "entity": "1", "status": "2", "statut": "2", "country_id": "1", "country_code": "FR",
		"fk_departement": "71", "phone": "0102030405", "fax": "0102030406", "barcode": "3760123456789",
		"barcode_type": "2", "warehouse_usage": "2", "model_pdf": "standard", "user_creation_id": "4"
	}
	"""
	let warehouse = try JSONDecoder().decode(DolibarrWarehouse.self, from: Data(json.utf8))
	#expect(warehouse.status == .warehouseOpenInternal)
	#expect(warehouse.countryCode == "FR")
	#expect(warehouse.stateId == "71")
	#expect(warehouse.fax == "0102030406")
	#expect(warehouse.barcode == "3760123456789")
	#expect(warehouse.barcodeType == "2")
	#expect(warehouse.usageCode == "2")
	#expect(warehouse.isExternal)
	#expect(warehouse.pdfModel == "standard")

	let body = try encodedObject(warehouse)
	#expect(body["country_code"] as? String == "FR")
	#expect(body["fk_departement"] as? String == "71")
	#expect(body["fax"] as? String == "0102030406")
	#expect(body["barcode"] as? String == "3760123456789")
	#expect(body["barcode_type"] as? String == "2")
	#expect(body["warehouse_usage"] as? String == "2")
	#expect(body["model_pdf"] as? String == "standard")
	#expect(try JSONDecoder().decode(DolibarrWarehouse.self, from: JSONEncoder().encode(warehouse)) == warehouse)

	let copied = DolibarrWarehouse()
	copied.copy(warehouse)
	#expect(copied == warehouse)
	let fields: [ReferenceWritableKeyPath<DolibarrWarehouse, String?>] = [
		\.countryCode, \.stateId, \.fax, \.barcode, \.barcodeType, \.usageCode, \.pdfModel
	]
	for field in fields {
		let edited = DolibarrWarehouse(copying: warehouse)
		#expect(edited == warehouse)
		edited[keyPath: field] = nil
		#expect(edited != warehouse)
	}
}

@Test func warehouseDecodesUnsetDetailsAsNil() async throws {
	let json = """
	{
		"id": "3", "label": "Main", "country_code": "", "fk_departement": "0", "fax": null, "barcode": "",
		"barcode_type": 0, "warehouse_usage": "0", "model_pdf": ""
	}
	"""
	let warehouse = try JSONDecoder().decode(DolibarrWarehouse.self, from: Data(json.utf8))
	#expect(warehouse.countryCode == nil)
	#expect(warehouse.stateId == nil)
	#expect(warehouse.fax == nil)
	#expect(warehouse.barcode == nil)
	#expect(warehouse.barcodeType == nil)
	#expect(warehouse.usageCode == nil)
	#expect(!warehouse.isExternal)
	#expect(warehouse.pdfModel == nil)

	let body = try encodedObject(warehouse)
	for key in ["country_code", "fk_departement", "fax", "barcode", "barcode_type", "warehouse_usage", "model_pdf"] {
		#expect(body[key] == nil)
	}
}

// MARK: - Stock movement fields

@Test func stockMovementLotFieldsRoundTrip() async throws {
	let sellBy = try #require(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2027, month: 1, day: 5)))
	let eatBy = try #require(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2027, month: 2, day: 10)))
	let moved = try #require(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 14)))
	let json = """
	{
		"id": "12", "product_id": "4", "warehouse_id": "2", "qty": "5", "type": "3", "label": "Reception", "price": "10.00000000",
		"inventorycode": "INV1", "movementcode": "INV1", "origin_id": "7", "origin_type": "reception", "fk_user_author": "1",
		"datem": \(Int(moved.timeIntervalSince1970)), "tms": 1798761600, "batch": "LOT-1",
		"sellby": \(Int(sellBy.timeIntervalSince1970)), "eatby": \(Int(eatBy.timeIntervalSince1970))
	}
	"""
	let movement = try JSONDecoder().decode(DolibarrStockMovement.self, from: Data(json.utf8))
	#expect(movement.batch == "LOT-1")
	#expect(movement.sellByDate == sellBy)
	#expect(movement.eatByDate == eatBy)

	let body = try encodedObject(movement)
	for key in ["batch", "lot"] {
		#expect(body[key] as? String == "LOT-1")
	}
	for key in ["sellBy", "dlc"] {
		#expect(body[key] as? String == "2027-01-05")
	}
	for key in ["eatBy", "dluo"] {
		#expect(body[key] as? String == "2027-02-10")
	}
	#expect(body["datem"] as? String == "2026-12-03")
	#expect(body["origin_type"] as? String == "reception")
	#expect(body["origin_id"] as? String == "7")

	let copied = DolibarrStockMovement()
	copied.copy(movement)
	#expect(copied == movement)
	let edits: [(DolibarrStockMovement) -> Void] = [{ $0.batch = nil }, { $0.sellBy = nil }, { $0.eatBy = nil }]
	for edit in edits {
		let edited = DolibarrStockMovement(copying: movement)
		#expect(edited == movement)
		edit(edited)
		#expect(edited != movement)
	}
}

@Test func stockMovementLeavesOutUnsetFields() async throws {
	for unset in [#""batch": null, "sellby": null, "eatby": null"#, #""batch": "", "sellby": "", "eatby": """#] {
		let json = #"{"id": "12", "product_id": "4", "warehouse_id": "2", "origin_id": "0", "origin_type": "", \#(unset)}"#
		let movement = try JSONDecoder().decode(DolibarrStockMovement.self, from: Data(json.utf8))
		#expect(movement.batch == nil)
		#expect(movement.sellByDate == nil)
		#expect(movement.eatByDate == nil)

		let body = try encodedObject(movement)
		for key in ["batch", "lot", "sellBy", "dlc", "eatBy", "dluo", "datem", "origin_type", "origin_id"] {
			#expect(body[key] == nil)
		}
	}
}

// MARK: - Expense report fields

/// A line as returned by `GET /expensereports/{id}/lines`
private let expenseReportLineJSON = """
{
	"id": "31", "rang": "1", "comments": "Client visit", "qty": "120", "value_unit": "0.60000000", "date": "2026-12-03", "dates": 1796256000,
	"fk_expensereport": "12", "fk_c_type_fees": "4", "fk_c_exp_tax_cat": "8", "fk_project": "5", "fk_ecm_files": "77",
	"type_fees_code": "EX_KME", "type_fees_libelle": "Mileage", "type_fees_accountancy_code": "625100",
	"projet_ref": "PJ2612-0005", "projet_title": "Website", "rule_warning_message": "Over the limit",
	"tva_tx": "20.0000", "vatrate": "20.0000", "vat_src_code": "T20", "total_ht": "60.00000000", "total_tva": "12.00000000", "total_ttc": "72.00000000",
	"localtax1_tx": "5.2000", "localtax2_tx": "-19.0000", "localtax1_type": "1", "localtax2_type": "5",
	"total_localtax1": "3.12000000", "total_localtax2": "-11.40000000", "array_options": []
}
"""

private func expenseReportData(lines: String = "[]", extra: String) -> Data {
	Data("""
	{
		"id": "12", "ref": "ER2612-0012", "status": 5, "date_debut": 1796083200, "date_fin": 1796256000,
		"date_modif": 1796256000, "date_valid": "", "date_approve": "", "date_refuse": "", "date_cancel": "",
		"fk_user_author": "4", "fk_user_validator": "2", "fk_user_valid": "4", "fk_user_approve": "2", "fk_user_refuse": "3", "paid": "0",
		"total_ht": "60.00000000", "total_tva": "12.00000000", "total_ttc": "72.00000000", "lines": \(lines), \(extra)
	}
	""".utf8)
}

@Test func expenseReportReadOnlyFields() async throws {
	let data = expenseReportData(lines: "[\(expenseReportLineJSON)]", extra: """
	"total_localtax1": "3.12000000", "total_localtax2": "-11.40000000", "user_author_infos": "Alice Martin",
	"user_validator_infos": "Bob Durand", "user_valid_infos": "Alice Martin", "linkedObjectsIds": {"project": {"9": "5"}}
	""")
	let report = try JSONDecoder().decode(DolibarrExpenseReport.self, from: data)
	#expect(report.totalLocalTax1Value == 3.12)
	#expect(report.totalLocalTax2Value == -11.4)
	#expect(report.userBeneficiaryName == "Alice Martin")
	#expect(report.userApproverName == "Bob Durand")
	#expect(report.userValidatedByName == "Alice Martin")
	#expect(report.validatedByUserId == "4")
	#expect(report.linkedObjectsIds == ["project": ["9": "5"]])
	#expect(report.lines.first?.projectRef == "PJ2612-0005")

	let body = try encodedObject(report)
	for key in ["total_localtax1", "total_localtax2", "user_author_infos", "user_validator_infos", "user_valid_infos", "linkedObjectsIds"] {
		#expect(body[key] == nil)
	}

	let copied = DolibarrExpenseReport()
	copied.copy(report)
	#expect(copied == report)
	#expect(copied.userApprovedById == "2")
	#expect(copied.userRefusedById == "3")
	let edits: [(DolibarrExpenseReport) -> Void] = [
		{ $0.totalLocalTax1 = nil }, { $0.totalLocalTax2 = nil }, { $0.userBeneficiaryName = nil }, { $0.userApproverName = nil },
		{ $0.userValidatedByName = nil }, { $0.linkedObjectsIds = nil }
	]
	for edit in edits {
		let edited = DolibarrExpenseReport(copying: report)
		#expect(edited == report)
		#expect(edited.hashValue == report.hashValue)
		edit(edited)
		#expect(edited != report)
	}
}

@Test func expenseReportEmptyReadOnlyFields() async throws {
	let data = expenseReportData(extra: """
	"total_localtax1": null, "user_author_infos": "", "user_validator_infos": "", "user_valid_infos": null, "linkedObjectsIds": []
	""")
	let report = try JSONDecoder().decode(DolibarrExpenseReport.self, from: data)
	#expect(report.totalLocalTax1Value == nil)
	#expect(report.userBeneficiaryName == nil)
	#expect(report.userApproverName == nil)
	#expect(report.userValidatedByName == nil)
	#expect(report.linkedObjectsIds == nil)
}

@Test func expenseReportLineFieldsRoundTrip() async throws {
	let line = try JSONDecoder().decode(DolibarrExpenseReportLine.self, from: Data(expenseReportLineJSON.utf8))
	#expect(line.expenseReportId == "12")
	#expect(line.projectTitle == "Website")
	#expect(line.feeTypeAccountingCode == "625100")
	#expect(line.ruleWarningMessage == "Over the limit")
	#expect(line.localTax1Type == "1")
	#expect(line.localTax2Type == "5")
	#expect(line.localTax1RateValue == 5.2)
	#expect(line.localTax2RateValue == -19)
	#expect(line.totalLocalTax1Value == 3.12)
	#expect(line.totalLocalTax2Value == -11.4)
	#expect(line.taxRateFraction == 0.2)

	let body = try encodedObject(line)
	#expect(body["fk_project"] as? String == "5")
	#expect(body["fk_c_exp_tax_cat"] as? String == "8")
	#expect(body["fk_ecm_files"] as? String == "77")
	#expect(body["vatrate"] as? String == "20.0000 (T20)")
	for key in ["vat_src_code", "fk_expensereport", "projet_ref", "projet_title", "type_fees_accountancy_code", "rule_warning_message",
				"localtax1_tx", "localtax2_tx", "localtax1_type", "localtax2_type", "total_localtax1", "total_localtax2"] {
		#expect(body[key] == nil)
	}

	let edits: [(DolibarrExpenseReportLine) -> Void] = [
		{ $0.projectId = nil }, { $0.vehicleCategoryId = nil }, { $0.attachedFileId = nil }, { $0.taxCode = nil }, { $0.expenseReportId = nil },
		{ $0.projectRef = nil }, { $0.projectTitle = nil }, { $0.feeTypeAccountingCode = nil }, { $0.localTax1Rate = nil },
		{ $0.localTax2Rate = nil }, { $0.localTax1Type = nil }, { $0.localTax2Type = nil }, { $0.totalLocalTax1 = nil },
		{ $0.totalLocalTax2 = nil }, { $0.ruleWarningMessage = nil }
	]
	for edit in edits {
		let edited = DolibarrExpenseReportLine(copying: line)
		#expect(edited == line)
		#expect(edited.hashValue == line.hashValue)
		edit(edited)
		#expect(edited != line)
		edited.copy(line)
		#expect(edited == line)
	}
}

@Test func expenseReportLineUnsetFields() async throws {
	// The fee type was deleted from the dictionary, and the line has no project, vehicle category, file or tax code
	let json = """
	{
		"id": "31", "rang": "0", "comments": "", "qty": "1", "value_unit": "12.00000000", "date": "2026-12-03", "dates": 1796256000,
		"fk_c_type_fees": "4", "fk_c_exp_tax_cat": "0", "fk_project": null, "fk_ecm_files": null, "type_fees_code": "TF_OTHER",
		"type_fees_libelle": null, "tva_tx": "20.0000", "vat_src_code": "",
		"total_ht": "10.00000000", "total_tva": "2.00000000", "total_ttc": "12.00000000"
	}
	"""
	let line = try JSONDecoder().decode(DolibarrExpenseReportLine.self, from: Data(json.utf8))
	#expect(line.feeTypeLabel.isEmpty)
	#expect(line.projectId == nil)
	#expect(line.vehicleCategoryId == nil)
	#expect(line.attachedFileId == nil)
	#expect(line.taxCode == nil)

	var body = try encodedObject(line)
	#expect(body["vatrate"] as? String == "20.0000")
	for key in ["fk_project", "fk_c_exp_tax_cat", "fk_ecm_files"] {
		#expect(body[key] == nil)
	}

	// "0" clears a field, and a code already in the rate isn't added twice
	line.projectId = "0"
	line.taxRate = "20 (T20)"
	line.taxCode = "T20"
	body = try encodedObject(line)
	#expect(body["fk_project"] as? String == "0")
	#expect(body["vatrate"] as? String == "20 (T20)")
}

/// `fk_user_author` is the beneficiary of an expense report, not its creator
@Test func expenseReportCreator() async throws {
	let data = expenseReportData(lines: "[\(expenseReportLineJSON)]", extra: #""fk_user_creat": "9""#)
	let report = try JSONDecoder().decode(DolibarrExpenseReport.self, from: data)
	#expect(report.userBeneficiaryId == "4")
	#expect(report.createdByUserId == "9")
	#expect(report.creationUserId == "9")
	#expect(DolibarrExpenseReport(copying: report).createdByUserId == "9")
	#expect(try encodedObject(report)["lines"] == nil)

	let unknown = try JSONDecoder().decode(DolibarrExpenseReport.self, from: expenseReportData(extra: #""fk_user_creat": null"#))
	#expect(unknown.createdByUserId == nil)
}
