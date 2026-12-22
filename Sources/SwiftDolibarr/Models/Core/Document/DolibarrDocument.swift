// Copyright 2026 M34D - William Mead
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

//
//  DolibarrDocument.swift
//  SwiftDolibarr
//
//  Created by William Mead on 26/05/2025.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A file attached to a Dolibarr object.
///
/// Decoded from the Dolibarr `/documents` REST API endpoint, which returns the files of an object
/// and, when they have one, the fields of their ECM entry.
///
/// - SeeAlso: ``DolibarrDownloadedDocument``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrDocument: Hashable, Codable, DolibarrObject {

    // MARK: - Properties

    /// Document ID: the ECM entry ID, or the file path when it has no ECM entry
    ///
    /// - Mapped Dolibarr property: **id**, or **ref** since Dolibarr v24
    public var id: String

    /// File name, as listed from the directory
    ///
    /// - Mapped Dolibarr property: **name**
    public var name: String?

    /// Absolute directory path, empty since Dolibarr v24
    ///
    /// - Mapped Dolibarr property: **path**
    public var path: String

    /// Name of the first directory level, usually the object reference
    ///
    /// - Mapped Dolibarr property: **level1name**
    public var level1name: String

    /// File path relative to the listed directory
    ///
    /// - Mapped Dolibarr property: **relativename**
    public var relativename: String

    /// Absolute file path, empty since Dolibarr v24
    ///
    /// - Mapped Dolibarr property: **fullname**
    public var fullname: String

    /// File modification date (Unix timestamp)
    ///
    /// - Mapped Dolibarr property: **date**
    public var date: Int

    /// File size in bytes
    ///
    /// - Mapped Dolibarr property: **size**
    public var size: Int

    /// Entry type, such as `file`
    ///
    /// - Mapped Dolibarr property: **type**
    public var type: String

    /// File name, as saved in the ECM entry
    ///
    /// - Mapped Dolibarr property: **filename**
    public var filename: String

    /// Directory of the file, relative to the documents directory
    ///
    /// - Mapped Dolibarr property: **filepath**
    public var filepath: String

    /// Whether the file was `generated` or `uploaded`
    ///
    /// - Mapped Dolibarr property: **gen_or_uploaded**
    public var genOrUploaded: String

    /// Type of the object the file is linked to, empty since Dolibarr v24
    ///
    /// - Mapped Dolibarr property: **src_object_type**
    public var srcObjectType: String

    /// ID of the object the file is linked to, empty since Dolibarr v24
    ///
    /// - Mapped Dolibarr property: **src_object_id**
    public var srcObjectId: String

    /// Share key of the public link, or `nil` when the file is not shared
    ///
    /// - Mapped Dolibarr property: **share**
    public var share: String?

    /// Position of the file among the object's files, which sets the order of product photos (read-only), Dolibarr v24+
    ///
    /// `nil` for files without an ECM entry or before Dolibarr v24.
    ///
    /// - Mapped Dolibarr property: **position**
    public var position: Int?

    /// Cover flag of the file (read-only), Dolibarr v24+
    ///
    /// - Mapped Dolibarr property: **cover**
    public var cover: String?

    /// MIME type of the file (read-only), Dolibarr v24+
    ///
    /// - Mapped Dolibarr property: **content-type**
    public var contentType: String?

    // MARK: - Enums

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case path
        case level1name
        case relativename
        case fullname
        case date
        case size
        case type
        case filename
        case filepath
        case genOrUploaded = "gen_or_uploaded"
        case srcObjectType = "src_object_type"
        case srcObjectId = "src_object_id"
        case share
        case position
        case cover
        case contentType = "content-type"
        case ref
    }

    // MARK: - Inits

    public init(
        id: String = "",
        name: String? = nil,
        path: String = "",
        level1name: String = "",
        relativename: String = "",
        fullname: String = "",
        date: Int = 0,
        size: Int = 0,
        type: String = "",
        filename: String = "",
        filepath: String = "",
        genOrUploaded: String = "",
        srcObjectType: String = "",
        srcObjectId: String = "",
        share: String? = nil,
        position: Int? = nil,
        cover: String? = nil,
        contentType: String? = nil
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.level1name = level1name
        self.relativename = relativename
        self.fullname = fullname
        self.date = date
        self.size = size
        self.type = type
        self.filename = filename
        self.filepath = filepath
        self.genOrUploaded = genOrUploaded
        self.srcObjectType = srcObjectType
        self.srcObjectId = srcObjectId
        self.share = share
        self.position = position
        self.cover = cover
        self.contentType = contentType
    }

    public init(from decoder: any Decoder) throws {
        do {
            #if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
            Logger.logWithoutSignal("\(Self.self).init.decode", category: .api)
            #endif
            let container = try decoder.container(keyedBy: CodingKeys.self)
            // dol_dir_list fields, returned by every Dolibarr version
            let name = try container.decodeIfPresent(MultiType.self, forKey: .name)?.stringValue
            let level1name = try container.decode(MultiType.self, forKey: .level1name).stringValue
            let relativename = try container.decode(MultiType.self, forKey: .relativename).stringValue
            self.name = name
            self.level1name = level1name
            self.relativename = relativename
            self.date = try container.decode(MultiType.self, forKey: .date).intValue ?? 0
            self.size = try container.decode(MultiType.self, forKey: .size).intValue ?? 0
            self.type = try container.decode(MultiType.self, forKey: .type).stringValue
            // Removed from the response since Dolibarr v24
            self.path = try container.decodeIfPresent(MultiType.self, forKey: .path)?.stringValue ?? ""
            self.fullname = try container.decodeIfPresent(MultiType.self, forKey: .fullname)?.stringValue ?? ""
            // ECM fields, missing for files without an ECM entry
            let filename = try container.decodeIfPresent(MultiType.self, forKey: .filename)?.stringValue ?? name ?? relativename
            let filepath = try container.decodeIfPresent(MultiType.self, forKey: .filepath)?.stringValue ?? ""
            self.filename = filename
            self.filepath = filepath
            self.genOrUploaded = try container.decodeIfPresent(MultiType.self, forKey: .genOrUploaded)?.stringValue ?? ""
            self.share = try container.decodeIfPresent(MultiType.self, forKey: .share)?.stringValue
            // ECM fields returned since Dolibarr v24, the position as a string
            self.position = try container.decodeIfPresent(MultiType.self, forKey: .position)?.intValue
            self.cover = try container.decodeIfPresent(MultiType.self, forKey: .cover)?.stringValue
            self.contentType = try container.decodeIfPresent(MultiType.self, forKey: .contentType)?.stringValue
            // ECM fields no longer returned since Dolibarr v24
            self.srcObjectType = try container.decodeIfPresent(MultiType.self, forKey: .srcObjectType)?.stringValue ?? ""
            self.srcObjectId = try container.decodeIfPresent(MultiType.self, forKey: .srcObjectId)?.stringValue ?? ""
            // ECM rowid is returned as id up to Dolibarr v23 and as ref since v24
            if let ecmId = try container.decodeIfPresent(MultiType.self, forKey: .id)?.stringValue
                ?? container.decodeIfPresent(MultiType.self, forKey: .ref)?.stringValue {
                self.id = ecmId
            } else if !filepath.isEmpty {
                self.id = "\(filepath)/\(filename)"
            } else {
                self.id = "\(level1name)/\(relativename)"
            }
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

    /// Creates an independent copy of another document
    public init(copying source: DolibarrDocument) {
        self.id = source.id
        self.name = source.name
        self.path = source.path
        self.level1name = source.level1name
        self.relativename = source.relativename
        self.fullname = source.fullname
        self.date = source.date
        self.size = source.size
        self.type = source.type
        self.filename = source.filename
        self.filepath = source.filepath
        self.genOrUploaded = source.genOrUploaded
        self.srcObjectType = source.srcObjectType
        self.srcObjectId = source.srcObjectId
        self.share = source.share
        self.position = source.position
        self.cover = source.cover
        self.contentType = source.contentType
    }

    // MARK: - Methods

    /// Overwrites every property with the values of another document
    public func copy(_ source: DolibarrDocument) {
        self.id = source.id
        self.name = source.name
        self.path = source.path
        self.level1name = source.level1name
        self.relativename = source.relativename
        self.fullname = source.fullname
        self.date = source.date
        self.size = source.size
        self.type = source.type
        self.filename = source.filename
        self.filepath = source.filepath
        self.genOrUploaded = source.genOrUploaded
        self.srcObjectType = source.srcObjectType
        self.srcObjectId = source.srcObjectId
        self.share = source.share
        self.position = source.position
        self.cover = source.cover
        self.contentType = source.contentType
    }

    // MARK: - Protocol methods

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(optional: name)
        hasher.combine(path)
        hasher.combine(level1name)
        hasher.combine(relativename)
        hasher.combine(fullname)
        hasher.combine(date)
        hasher.combine(size)
        hasher.combine(type)
        hasher.combine(filename)
        hasher.combine(filepath)
        hasher.combine(genOrUploaded)
        hasher.combine(srcObjectType)
        hasher.combine(srcObjectId)
        hasher.combine(optional: share)
        hasher.combine(optional: position)
        hasher.combine(optional: cover)
        hasher.combine(optional: contentType)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(name, forKey: .name)
        try container.encodeIfNotEmpty(path, forKey: .path)
        try container.encode(level1name, forKey: .level1name)
        try container.encode(relativename, forKey: .relativename)
        try container.encodeIfNotEmpty(fullname, forKey: .fullname)
        try container.encode(date, forKey: .date)
        try container.encode(size, forKey: .size)
        try container.encode(type, forKey: .type)
        try container.encode(filename, forKey: .filename)
        try container.encodeIfNotEmpty(filepath, forKey: .filepath)
        try container.encodeIfNotEmpty(genOrUploaded, forKey: .genOrUploaded)
        try container.encodeIfNotEmpty(srcObjectType, forKey: .srcObjectType)
        try container.encodeIfNotEmpty(srcObjectId, forKey: .srcObjectId)
        try container.encodeIfPresent(share, forKey: .share)
        try container.encodeIfPresent(position, forKey: .position)
        try container.encodeIfPresent(cover, forKey: .cover)
        try container.encodeIfPresent(contentType, forKey: .contentType)
    }

    public static func == (lhs: DolibarrDocument, rhs: DolibarrDocument) -> Bool {
        lhs.id == rhs.id
        && lhs.name == rhs.name
        && lhs.path == rhs.path
        && lhs.level1name == rhs.level1name
        && lhs.relativename == rhs.relativename
        && lhs.fullname == rhs.fullname
        && lhs.date == rhs.date
        && lhs.size == rhs.size
        && lhs.type == rhs.type
        && lhs.filename == rhs.filename
        && lhs.filepath == rhs.filepath
        && lhs.genOrUploaded == rhs.genOrUploaded
        && lhs.srcObjectType == rhs.srcObjectType
        && lhs.srcObjectId == rhs.srcObjectId
        && lhs.share == rhs.share
        && lhs.position == rhs.position
        && lhs.cover == rhs.cover
        && lhs.contentType == rhs.contentType
    }

}
