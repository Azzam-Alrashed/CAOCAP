# Freeform sync and real-time collaboration: Coherence CRDTs, CloudKit sharing, SharePlay/FaceTime and Messages

Research date: 2026-12-12. Local evidence comes from this Mac running macOS 27.2 (Freeform 5.1) and the Xcode iOS 27.2 SDK. Commands used (read-only, Apple-signed system binaries only, no downloaded code run): `dyld_info -exports` / `-imports` / `-dependents`, `xcrun swift-demangle`, `strings -a`, and `grep` over SDK `.swiftinterface`/headers. Local links below use `file://` paths; they are primary evidence but **name-level only**. Symbol names show what exists, not exactly how it behaves. Statements about behavior from names are listed under Inferences.

## 1. What is Coherence: CRDT types and primitives, the capsule concept, encoding versions, schema/versioning, its CloudKit layer; which Apple apps use it and since when?

### Takeaway
Coherence is Apple's private, Swift-native, generic CRDT library. It has typed CRDT building blocks (registers, counters, sets, dictionaries, ordered sets, sequences with moves, trees, plain and attributed text, assets, references) that compose into a **Capsule**: a self-contained, versioned document. A Capsule carries a version vector and can be merged whole or by delta, serialized, undone, and synced through file, peer-to-peer "multicast" or CloudKit managers. Its CloudKit bridge (`_Coherence_CloudKit_Private`) maps CRDT deltas onto a private CloudKit "mergeable delta" SPI. On macOS 27.2, Coherence is linked by Freeform, Journal, Maps, Weather, the public PaperKit and HealthKit frameworks, and the private Notes, Books, Stickers, Shortcuts (WorkflowKit) and Weather frameworks. Only Freeform links the CloudKit bridge.

### Cited Findings
**Framework identity**
- `Coherence.framework` and `_Coherence_CloudKit_Private.framework` exist in `/System/Library/PrivateFrameworks` on macOS 27.2. Both report bundle version "1.0 / 1". Coherence is built "zippered (macOS/Catalyst)" with minOS 27.2. The Coherence export table has about 6,225 symbols, almost all Swift-mangled (module `Coherence`). — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- Coherence is not in the public iOS 27.2 SDK; the SDK has no Coherence entry under PrivateFrameworks. — [Local: iOS 27.2 SDK](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/PrivateFrameworks)
- One third-party project says Coherence "ships no .swiftinterface". To call it, the author hand-wrote a minimal `Coherence.swiftmodule` declaring only `CRContext`, `Capsule<A>`, `CRDataStoreBundle<A>`, `CRDT` and a few enums. It links against the SDK's `.tbd` stub. — [chrisns/apple-notes-to-obsidian](https://github.com/chrisns/apple-notes-to-obsidian)
- Version history from The Apple Wiki, **search snippet only** (the page returned HTTP 403 to direct fetch): a private framework "Coherence" is listed as available from iOS 13.0, and "_Coherence_CloudKit_Private" from iOS 16.0. A second search snippet confirmed only the iOS 16.0 entry for the CloudKit bridge. — [The Apple Wiki: PrivateFrameworks](https://theapplewiki.com/wiki/Filesystem:/System/Library/PrivateFrameworks)

**CRDT type catalogue (exported Swift type names, demangled)**
- Core protocols and infrastructure: `CRDT`, `AnyCRDT`, `PartialCRDT`, `CRValue`, `AnyCRValue`, `CRType`, `CRCodable`, `CRMergeable`, `MergeResult`, `CREncoder`, `CRDecoder`, `CRContext`, `CRKeyPath` (initializable from `String`, `UUID`, `Data` or a sequence of key paths), `CRVersion`, `Timestamp`, `FinalizedTimestamp`, `CRAffinity`, `ReferenceVisitor`, `ReferenceDifferencer`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- Registers and counters: `CRRegister<A>` (has `init(_:clock:)` and `init(wrappedValue:)`, so it is usable as a property wrapper), `CRDTRegister<A>`, `CRMaxRegister<A>` (also `init(wrappedValue:)`), `CRCounter`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- Collections: `CRSet`, `CRDictionary` (plus a legacy `CRDictionary_v1`), `CRDTDictionary`, `CROrderedSet`, `CROrderedDictionary`, `CRArray`, `CRSequence`, a `Move` struct (`from`, `to`, `fromInSequence`, `toInSequence`), `CROrderedTree` (`init(uniqueNodesAndParents:)`), `CRUnorderedTree`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- Text: `CRString` (with `Cursor`) and `CRAttributedString<A>` (with `Attributes`, `Runs`, `Substring`, `Cursor`, `init(NSAttributedString)`, `init(_:transformAttributes:)`, `merge(_:) -> MergeResult`, `merge(delta: Partial)`), plus `CRAttributeStringKey`, `CRAttributeStringAttributeScope`, `CursorRange`, `CursorIndexable`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- Structs and unions: `CRStruct_0` … `CRStruct_10_Final` and `CRStruct_Base_1…10`, with generic `Type_1…Type_N` parameters. `CRValueStruct` and `CRExtendableValueStruct`. Tagged unions `Tagged_1…Tagged_10`, each with `Enum`, `AnyType` and an **`Unknown`** case, plus `TaggedValue_N`, `SharedTagged_N`, `WeakTagged_N`. `CRExtensible<A>` (`rawValue`, `isDefaultState`), `UnknownProperties`, `UnknownValueProperties`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- References and assets: `Ref`, `WeakRef`, `Reference`, `RefContainer`, `MutableRefContainer`, `RefBinding`, `CRAsset` (content-addressed: `digest`, `init(lazyAssetWithDigest:assetManager:)`, `read(waitIfUnavailable:withAccessor:)`), `CRStableAsset`, `CRAssetManager` (has `encryptionDelegate`), `EncryptionDelegate`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- Every major CRDT type has nested `MutatingAction`, `ObservableDifference` and `Partial` and/or `MergeableDelta` types. `MergeResult` exposes `merged`, `hasDeltaFromOriginal`, `hasDeltaFromOther`, `hasNonMetadataDeltaFromOriginal` and `addedNewMetadata`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)

**Version vectors and timestamps**
- `CRVersion` has `subscript(UUID) -> IndexSet?`, `replicaCount`, `isSuperset(of:)`, `isStrictSuperset(of:)`, `isDisjoint(with:)`, `hasDelta(from:)`, `finalized(_:)` and `finalizeTimestamps(_:)`. `FinalizedTimestamp` is `init(replica: UUID, counter: Int)` with `nextUnique()`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)

**The Capsule**
- `Capsule<Root>` is the document container. Its API:
  - Identity and versioning: `init(_:id:)`, `init(_:CRContext, id:initClosure:)`, `root`, `rootID`, `rootRef`, `baseID`, `version: CRVersion`, `version(for: CRKeyPath)`, `versionUUID`.
  - Mutation: `mutate { }`.
  - Merging: `merge(_:) -> MergeResult`, `merging(_:)`, `mergingWithResult(_:)`.
  - Deltas: `delta(_:from:) -> CapsuleMergeableDelta?`, `merge(delta: CapsuleMergeableDelta) -> Bool`, `hasDelta(from:)`, `observableDifference(from:)`.
  - Undo: `actionUndoingDifference(from:) -> UndoAction?`, `apply(UndoAction)`.
  - Sub-documents: `encapsulate(crdt:id:)`, `Capsule.Ref.import(...)`.
  - Serialization: `serializedData(_:version:allowedAppFormats:fileSignature:)`, `serializedDataWithAssets(...)`, `init(serializedData:allowedAppFormats:fileSignature:)`.
  - Other: `minAppFormatVersion: Int16`, `isReferentiallyConsistent`, `hashState(from:)`, `copyAssets(to:)`, cached values.

  `CapsuleMergeableDelta` has `deltaSerializedData(_:version:)`, `init(serializedData:version:in:)` and `finalizeTimestamps`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)

**Encoding versions and format errors**
- `CRCodableVersion` exports exactly five cases, `version1` … `version5`. Types report `minEncodingVersion`, and `CRStruct_Base` reports `additionalFieldsMinEncodingVersion`. `CRCodingError` cases: `incompatibleCoherenceFormatTooNew`, `incompatibleCoherenceFormatTooOld`, `incompatibleDataFormat`, `incompatibleUserFormat`, `invalidHeader`, `invalidUse`, `malformedData`, `typeDoesNotSupportCoding`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- Conflicting numbering: one converter says it reads "private Coherence CRDT encoding versions 6 and 7" from Freeform's store, credits field mappings to "libfreeform research", and has tests for "malformed protobuf" input. — [apendix123/freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio). This conflicts with the five `CRCodableVersion` cases exported on macOS 27.2 ([Local](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)) and with a Notes "Paper" decoder that passes `allowedEncodings: [.version1 ... .version4]` and `allowedAppFormats: [0 ... 5]` ([chrisns/apple-notes-to-obsidian](https://github.com/chrisns/apple-notes-to-obsidian)). Unresolved; see Gaps.
- libfreeform (by GitHub user can1357, Rust plus a WASM npm build) parses Freeform pasteboard flavors (`com.apple.freeform.CRLNativeData`, `com.apple.freeform.TSUDescription`, `CRLNativeMetadata`, `CRLAsset.*`, `com.apple.drawing`). It says native decoding uses "Freeform's object directories and Coherence schemas, not byte-pattern scans", and that "Private CRL formats remain OS-version fragile, so unsupported fields retain their bounded raw records". — [can1357/libfreeform](https://github.com/can1357/libfreeform); [docs.rs libfreeform](https://docs.rs/crate/libfreeform/latest)

**Sync managers inside Coherence**
- `CRDataStoreBundle<A>` is an on-disk bundle store:
  - `init(_:sync:at:allowedEncodings:allowedAppFormats:writableAppFormats:)` and `init(...fileFormatVersion: Int16?)`
  - `merge(_:)`, `sync(_:)`, a Combine `publisher` and an `AsyncStream` of `updates`
  - read policy `CRDataStoreBundleReadFileVersionPolicy`: `.current`, `.all`, `.allMergingToFile`

  — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- `CRCustomFileSyncManager`, `CRCustomFileSync` and `CRBinaryFileSync` read and write a `Capsule` at a URL through an `NSFileCoordinator`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- `CRMulticastSyncManager<A>` is a live peer channel:
  - `init(_:model:appFormat:identifier:catchup:)` and `init(...sendHeartbeats:)`, `setLink(CRMulticastLink)`
  - `receive(Data)`, `isValidMessage(Data)`, `sync(_:sendDelta:)`, `merge(_:sendDelta:)`, `alwaysSendFullModel`
  - catch-up modes `.never`, `.onConnectOrFail`, `.onConnectOrFailWithHeartbeat`

  — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- `CRContext(for: URL, encryptionDelegate:)` ties a context to a storage location and an optional encryption delegate. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)

**The CloudKit bridge**
- `_Coherence_CloudKit_Private` exports 26 symbols. They boil down to:
  - `CRCKMergeable<A>` with `init(crdt:context:)`, `crdt`, `merge([CKMergeableDelta]) throws` and `mergeableDeltas(for: CKMergeableDeltaMetadata?) throws -> [CKMergeableDelta]`
  - error `CRCKError.missingCRDT`

  — [Local: _Coherence_CloudKit_Private exports](file:///System/Library/PrivateFrameworks/_Coherence_CloudKit_Private.framework/_Coherence_CloudKit_Private)
- CloudKit.framework itself exports a "mergeable" SPI:
  - Value and delta classes: `CKMergeableRecordValue`, `CKMergeableValueID`, `CKMergeableDelta`, `CKMergeableDeltaID`, `CKMergeableDeltaMetadata`, `CKMergeableDeltaMetadataReplacementValues`, `CKMergeableDeltaVectors`, `CKMultiValueMergeableDeltaRegister(State)`
  - Operations: `CKUploadMergeableDeltasOperation`, `CKFetchMergeableDeltasOperation`, `CKFetchMergeableDeltaMetadataOperation`, `CKReplaceMergeableDeltasOperation`
  - Metrics keys such as `MergeableSavedDeltaCount`, `MergeableReplacedDeltaCount`, `MergeableFetchedDeltaCount`, `MergeableAssetCount`
  - `CKAssetID.mergeableDeltaID`

  — [Local: CloudKit exports](file:///System/Library/Frameworks/CloudKit.framework/CloudKit)
- None of these "mergeable" APIs appear in the public iOS 27.2 SDK CloudKit headers (0 matches). `CKSyncEngine` is public (`CKSyncEngineConfiguration.h`, `CKSyncEngineEvent.h`). — [Local: iOS 27.2 SDK CloudKit headers](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/CloudKit.framework/Headers)

**Who links Coherence (macOS 27.2, `dyld_info -dependents` over about 3,000 app and framework binaries)**
- Apps: Freeform (Coherence + `_Coherence_CloudKit_Private`, the only app linking the bridge), Journal, Maps, Weather.
- Public frameworks: PaperKit, HealthKit.
- Private frameworks: NotesShared, NotesUI, NotesEditor, JournalShared, BookDataStore, Stickers, WeatherCore, WorkflowKit.

  — [Local: Freeform](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform), [Local: PaperKit](file:///System/Library/Frameworks/PaperKit.framework/PaperKit), [Local: NotesShared](file:///System/Library/PrivateFrameworks/NotesShared.framework/NotesShared)
- Which Coherence types each consumer imports, from `dyld_info -imports` (counts are mangled-symbol references):
  - **Freeform**, about 1,300 imports: `CRAttributedString`, `Capsule`, `CROrderedSet`, `CRContext`, `CRDictionary`, `CRStruct_0…7`, `CROrderedDictionary`, `Ref`, `CRMaxRegister`, `CRRegister`, `CRValueStruct`, `CRExtensible`, `CapsuleMergeableDelta`, `CRMergeable`, `CRCKMergeable`, `EncryptionDelegate`.
  - **PaperKit**, 612 imports: `CRAttributedString`, `Capsule`, `CROrderedSet`, `CRRegister`, `CRDictionary`, `Ref`/`WeakRef`, `CRAsset`, `FinalizedTimestamp`, `CRSequence`, `CRVersion`, `CRExtensible`, `CRDataStoreBundle`, **`CRMulticastSyncManager`/`CRMulticastLink`**, `CRAssetManager`, `EncryptionDelegate`.
  - **Journal**: `CRAttributedString`, `CRSet`, `CRExtensible`, `CROrderedSet`.
  - **Maps**: only 4 imports.
  - NotesShared, HealthKit, WorkflowKit, Stickers, BookDataStore, JournalShared and WeatherCore showed 0 parsable imports despite linking (tool limitation or indirect use).

  — [Local: Freeform imports](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform), [Local: PaperKit imports](file:///System/Library/Frameworks/PaperKit.framework/PaperKit), [Local: Journal imports](file:///System/Applications/Journal.app/Contents/MacOS/Journal)
- Notes' current handwriting attachment type `com.apple.paper` is "a CRDT working state managed by Coherence". Its bundle's `data.sqlite3` stores "PKInk-shaped protobuf inside a Coherence envelope", read via `CRDataStoreBundle<Paper>.read(...)`; PaperKit's internal `Paper` type is the `CRDT` that the `Capsule` wraps. The older `com.apple.drawing.2` type is a serialized `PKDrawing`. About 5% of roughly 200 Paper bundles crashed the decoder. The repo was archived Aug 3, 2026. — [chrisns/apple-notes-to-obsidian](https://github.com/chrisns/apple-notes-to-obsidian)
- PaperKit's public API (iOS 26+, extended in 27) exposes:
  - `PaperMarkup.init(dataRepresentation:)` and `dataRepresentation() async throws`
  - `append(contentsOf:)` (another `PaperMarkup` or a `PKDrawing`)
  - `FeatureSet` (with `contentVersion`, `.version1`, `.latest`) and `removeContentUnsupported(by:)`

  It has **no merge API**. — [Local: PaperKit public swiftinterface, iOS 27.2 SDK](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface)

### Inferences
- **A delta-state CRDT library.** The `Partial`/`MergeableDelta` types on every CRDT, plus `Capsule.delta(from:)` and `merge(delta:)`, mean replicas can ship small deltas instead of whole documents. `CRVersion` maps replica UUID to an `IndexSet` of counters, which is a version vector that can represent gaps (dots). That suggests causal-context tracking as in delta-CRDT designs.
- **Lamport-style registers.** `CRRegister(_:clock:)` suggests a last-writer-wins register ordered by a logical clock. `CRMaxRegister` suggests "max value wins".
- **Provisional timestamps.** `finalizeTimestamps` and `FinalizedTimestamp` suggest edits get provisional timestamps that are finalized (assigned permanent replica and counter values) at save or sync time.
- **A Swift schema language.** Property-wrapper inits (`init(wrappedValue:)`), `CRStruct_N` generic structs and `Tagged_N` unions suggest model types are declared as Swift structs whose fields are CRDTs. Each `Tagged_N` has an `Unknown` case and there are `UnknownProperties` types. That is a forward-compatibility design: an older client keeps and round-trips fields or variants it doesn't understand instead of dropping them.
- **Graphs inside one document.** `Ref`/`WeakRef` and `encapsulate`/`import` let one Capsule hold an object graph (board → items → text) with references that survive merges. `isReferentiallyConsistent` checks dangling references.
- **Three versioning axes.** (a) Coherence's own wire encoding (`CRCodableVersion`, errors "format too new/old"), (b) an app-defined format number (`allowedAppFormats`/`minAppFormatVersion`, `Int16`), and (c) app-level feature gating such as Freeform's MinRequiredVersion (Q2/Q5) and PaperKit's `FeatureSet.contentVersion`.
- **Server-side delta log.** The CloudKit "mergeable" SPI likely lets the server store a record field as an append-only log of opaque, possibly encrypted CRDT deltas, with no read-modify-write conflicts. Clients upload and fetch deltas. "Replace" operations with `ReplacementValues` compact the log into a snapshot, and `CKMergeableDeltaVectors` tells clients which deltas a snapshot covers. `CRCKMergeable` adapts any Coherence CRDT to that SPI. This is Apple-only: it isn't in the public SDK.
- **PaperKit is a Coherence client.** Because PaperKit imports `CRMulticastSyncManager`, PaperKit content (Notes' Paper, possibly Freeform drawing surfaces) can likely be live-synced by Apple apps. But third-party PaperKit apps such as CAOCAP only get opaque `dataRepresentation()` blobs and `append`, so they can't use Coherence merging and must build their own sync or merge layer.
- **Non-collaborative uses.** Coherence use in Weather, Maps, Stickers, Books, Shortcuts and HealthKit points to multi-device sync of user state (ordered lists, sets, settings), not just collaboration. Their exact uses are unknown.

### Gaps
- No Apple primary documentation, talk or paper describes Coherence; everything here is reverse-engineered or from symbol names.
- The "encoding versions 6 and 7" claim (freeform-to-drawio) can't be reconciled with the `version1`–`version5` enum without reading that repo's decoder or the libfreeform `docs/FORMAT.md` (not fetched). It may be a different header field or a raw value offset.
- `CapsuleSchema` appears as a string in Freeform ([Local](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)), but its role (schema registry or migration) isn't established.
- First-use dates: Coherence "since iOS 13.0" and the bridge "since iOS 16.0" rest on an Apple Wiki search snippet. Which app used Coherence in iOS 13–15 is unknown. Per-app adoption dates (Journal, launched iOS 17.2; Weather; Maps; and so on) weren't established. Only current macOS 27.2 linkage was checked; iOS binaries weren't scanned.
- Exact CRDT algorithms (for example whether `CRSequence` is RGA-, Logoot- or Fugue-like, or how tree moves resolve cycles) can't be read from symbol names.

## 2. How do Freeform edits reach a user's other devices and collaborators: CloudKit records/zones/CKShare, the "fast sync" channel, presence/cursors/follow, conflict resolution, offline edits, assets, and encryption under ADP?

### Takeaway
Freeform has two layers. **Durable sync** stores boards in a local SQLite store as Coherence CRDT blobs (columns such as `crdtData`/`capsuleData`) and syncs them through Apple's **CKSyncEngine** (Apple has said publicly that Freeform uses it). CRDT-bearing fields are saved as private **CKMergeableRecordValue** deltas, so concurrent edits merge instead of conflicting. Each board lives in its own CloudKit record zone, shared via a zone-level `CKShare`. The **fast-sync layer**, which Apple's launch PR calls "fast-sync capabilities", uses an "opportunistic" GroupActivities `GroupSession` (including "MeToMe" sessions between one user's own devices). Over it Freeform broadcasts encrypted CKRecord payloads, in-progress drawing and drag commands, cursor presence and follow-along state through `GroupSessionMessenger`. Under Advanced Data Protection, Freeform data and collaboration stay end-to-end encrypted only if all participants have ADP on.

### Cited Findings
**Apple's public statements**
- "Freeform boards are stored in iCloud, so users can stay in sync across devices". Collaborators "can view others' contributions as they add content or make edits", and the app comes "with fast-sync capabilities and iCloud integration". Up to 100 collaborators per board. Launched Dec 13, 2022 with iOS 16.2, iPadOS 16.2 and macOS Ventura 13.1. — [Apple Newsroom, Dec 13 2022](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/)
- WWDC23 "Sync to iCloud with CKSyncEngine" (session 10188, June 2023): "The sync engine is being used by several apps and services across the system, including the Freeform app." NSUbiquitousKeyValueStore "was rewritten on top of the sync engine". The session's recommended model is one engine per database (private and shared). — [WWDC23 10188](https://developer.apple.com/videos/play/wwdc2023/10188/)
- CKSyncEngine handles retries and scheduling. It persists serialized state, queues pending record-zone changes, sends batches, saves zones before records, retries transient errors (`networkFailure`, `networkUnavailable`, `serviceUnavailable`, `requestRateLimited`), runs on the system task scheduler, and fetches on push. On `serverRecordChanged` the app must merge the server record and re-queue. — [WWDC23 10188](https://developer.apple.com/videos/play/wwdc2023/10188/)

**CKSyncEngine and CKMergeable in the macOS 27.2 binary**
- Freeform has types `CRLSyncEngine`, `CRLSyncEngineDelegate`, `CRLSyncEngineMetadata` and `CRLSyncEngineState`. Its logs include "Received new SyncEngine event", "SyncEngine fetched changed record with type: … recordChangeTag: … modificationDate", "SyncEngine fetched changed zone with id … changeTag" and "Fetching targeted changes for zoneID". — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- CKMergeable use: "Failed to deserialize remote CKMergeableRecordValueData for board %@" / "…for item %@", "Merging of Surface CKMergeable failed…", "Merging of Table CKMergeable failed…", "Failed to merge oldCKMergeableRecordValue up with new CKMergeableRecordValue between two CKRecords in the same batch", "CKMergeable path for mergeFreehandDrawing should never be called with .trackAsUnsyncedChanges" and "Board %@ set ckShare to nil with reason: purgeLocallyUnlessCKMergeable". Freeform imports `CRCKMergeable` and `CapsuleMergeableDelta`. — [Local: Freeform strings/imports](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Error fallback: "Unexpected record error received, fetching records for zoneID to overwrite." — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

**Record and zone model**
- Remote record kinds: `CRLBoardSyncRemoteRecord`, `CRLBoardItemSyncRemoteRecord`, `CRLBoardShareSyncRemoteRecord`, `CRLAssetSyncRemoteRecord`, `CRLFreehandDrawingBucketSyncRemoteRecord`, `CRLFolderSyncRemoteRecord`, `CRLFolderMetadataSyncRemoteRecord` and `CRLFolderShareSyncRemoteRecordIdentifier`. There is also a local `CRLFreehandDrawingBucketSyncLocalChangeRecord`. — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Sync source files (from embedded build paths), under `Source/Sync/`: `CRLSyncController`, `CRLBoardSyncLogicProvider`, `CRLZoneShareController`, `CRLBoardShareController`, `CRLFolderShareController`, `CRLCloudSharingDelegate`, `CRLCloudKitShareNameHelper`, `CRLCloudFetchedChangesCollection`, `CRLAssetUploadTracker`, `CRLCloudAssetDownloader`, `CRLCloudQuotaMessagingObserver`, `CRLiCloudStatusObserver`, `CRLPublicCloudDataController`, `CRLSendACopyBoardDataHandler`, `CRLSharedHighlightController`, `CRLTree`. — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Zone-per-board sharing: "Attempting to save a CKShare whose zoneID (%@) does not match the board's zoneID (%@) for board %@". — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

**Local store**
- The local store is SQLite (Freeform links `libsqlite3`) under `~/Library/Containers/com.apple.freeform/Data/Library/Freeform/Boards`, in WAL mode. Assets are stored beside it. — [apendix123/freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio); [Local: Freeform linkage](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- CRDT column and field names in the binary: `crdtData`, `capsuleData`, `capsule_data`, `capsuleDataDelta`, `partialCapsuleData`, `capsuleMergeableData`, `boardCRDTData`, `commonCRDTData`, `specificCRDTData`, `partialSpecificCRDTData`, `textStorageCRDTData`, `textAttributesCRDTData`, `containerCRDTData`. Per-kind blobs: `shapeCRDTData`, `stickyCRDTData`, `imageCRDTData`, `movieCRDTData`, `fileCRDTData`, `urlCRDTData`, `usdzCRDTData`, `freehandCRDTData`; capsules `tableItemCapsule`, `surfaceItemCapsule`, `unknownItemCapsule`; and `_preserveCRDTMetadata`, `clearCRDTMetadata`. — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Third-party write paths: one Freeform automation project rates direct database writes "Not recommended; would bypass app model and merge behavior" and describes the data as a "Coherence CRDT/CloudKit model". It writes through the clipboard, Shortcuts or UI automation instead. — [drewocarr/freeform-mcp](https://github.com/drewocarr/freeform-mcp)
- Ordering and deletion: the converter's notes mention "ordered-set paint order", "duplicate ordered-set timestamps" and "persistent tombstones" in board data. — [apendix123/freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)

**Real-time "fast sync" layer (`Source/Sync/RealTime/`)**
- Source files: `CRLBoardRealTimeChangeCoordinator`, `CRLBoardRealTimeSyncDataSource`, `CRLContiguousChunkedRealTimeMessageBuffer`, `CRLFollowCoordinator`, `CRLOpportunisticGroupSessionManager`, `CRLRealTimeMessengerImplementation`. — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Protocols: `CRLRealTimeChangeRecord`, `CRLRealTimeChangeEncoder`/`Decoder`, `CRLRealTimeDataEncrypting`, `CRLRealTimeMessengerProtocol`, `CRLChunkedRealTimeMessageBuffer`, `CRLRealTimeMessageProtobufCoding`, `CRLGroupSessionSyncDataSource`, `CRLOpportunisticGroupSessionProvider`, `CRLBoardLibraryRealTimeCollaborationDelegate`. — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Session lifecycle: "CRLBoardShareSession: state changed to .joined. ID: %@, MeToMe: %@, isFastSync: %@" (also `.waiting`, `.invalidated`); "Created new GroupSessionMessenger for group session id %@"; "[Automation] … Initialize CRLOpportunisticMeToMeGroupSessionProvider"; "GroupActivity already exists for isMeToMe: %@, should not activate"; "Failed to activateOpportunisticRealTimeCollaboration"; analytics event `CRLAnalyticsFastSyncSessionInvalidation`. — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Payload: "Transfer encryptedCKRecordData of size %d to all participants on group session UUID", "Unreliable transfer encryptedCKRecordData…", "Process received encrypted message of size %d … on group session UUID", "Cannot append a real-time message chunk with invalid encryption state to the buffer. Chunk chainID %@, chunk index %d", "Board real-time sync additional message encryption (CloudKit share encryption) state", "Cached device to device encryption availability", and "Received an encrypted message with version (%d) that is greater than the last supported version (%d) by this device. Dropping the message". — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Access control: "GroupActivity Participant %@ more than one CKShare Participant and one of them does not have write access, so block all." — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- In-progress gestures: "-[CRLFreehandDrawingToolStroke p_enqueueRealTimeCommandsForPathUpdateIfNeeded]", "beginDynamicOperationWithRealTimeCommands:" on shape, canvas and freehand-transform layouts, and "mergeDatabaseChanges() ignoring … because it is pending deletion, or is a realTimePeerDeletedItemIds". — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Presence and follow: `CRLCollaboratorCursorHUDController initWithCollaboratorPresence:…isFollowing:isLocalParticipant:`, `collaboratorCursorSelectionPathChangedFromSelectionPath:toSelectionPath:collaboratorPresence:`, `localPresenceUUID`, `CRLFollowCoordinator`, and UI strings "%@ started following along with you." / "%d people started following along with you." — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- User-facing behavior (Freeform User Guide 4.0, macOS 26):
  - Changes are saved in iCloud, and "All participants who have the board open can see the changes you and others make in real time".
  - A Participant Cursors toggle, colored participant bars, jump-to-participant, and Follow Along, which stops automatically "If you make edits or change the zoom while you're following someone".

  — [Freeform User Guide: Collaborate on a shared board](https://support.apple.com/en-ae/guide/freeform/frfm4e6e2c9a6/4.0/mac/26)

**Encryption under ADP**
- Freeform is "In transit & on server" (Apple-held keys) under Standard Data Protection and end-to-end encrypted (keys on trusted devices) under ADP. "The collaboration feature in Freeform" keeps E2E "as long as all participants have Advanced Data Protection enabled". With "Send a Copy" by link, the board is "stored in an unencrypted state while the sharing link is active". Page published Jan 5, 2026. — [Apple Support: iCloud data security overview](https://support.apple.com/en-us/102651)
- Under ADP, CloudKit record fields must be "explicitly declared as encrypted" in the container schema and are read and written via encrypted-value APIs. ADP protects those fields and "all CloudKit assets". Metadata such as modification dates and checksums stays under standard protection. With ADP, Apple servers "are used only to establish sharing but don't have access to the encryption keys". Keynote, Numbers and Pages don't support ADP: for real-time collaboration their document keys are uploaded to Apple's servers. — [Apple Platform Security: Advanced Data Protection](https://support.apple.com/guide/security/advanced-data-protection-for-icloud-sec973254c5f/web)
- Freeform encryption strings: "Attempted to return an encrypted value with unexpected type from CKRecord", "Attempting to repair encryption settings", `bestEffortUnencryptedChanges`. Freeform imports Coherence's `EncryptionDelegate` and links CryptoKit. — [Local: Freeform strings/imports](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

**Assets**
- `CRAsset` is content-addressed (`digest`, lazy assets by digest) and managed by a `CRAssetManager` with an `encryptionDelegate`. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- CloudKit's `CKAssetID` carries a `mergeableDeltaID` and there is a `MergeableAssetCount` metric, so assets can be attached to mergeable deltas. — [Local: CloudKit exports](file:///System/Library/Frameworks/CloudKit.framework/CloudKit)
- Freeform has `CRLAssetSyncRemoteRecord`, `CRLAssetUploadTracker` and `CRLCloudAssetDownloader`, with logs "Downloaded record containing asset. RecordID: %@ zoneName: %@" and "Couldn't find asset with UUID %@". — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

### Inferences
- **Durable path.** Each board is a CloudKit record zone (sharable as a zone-wide `CKShare`). The board, each board item, freehand-drawing "buckets", folders and assets are separate CKRecords. Their CRDT payloads are `CKMergeableRecordValue` fields fed by `Capsule.delta(...)` → `CRCKMergeable.mergeableDeltas` (upload) and `CRCKMergeable.merge([CKMergeableDelta])` (download). Because the server appends deltas, two people editing the same item offline both upload and both converge. The `serverRecordChanged` conflict path in WWDC23 is mostly avoided for CRDT fields and kept for ordinary fields or recovery ("fetching records for zoneID to overwrite").
- **Freehand drawing is bucketed.** Strokes are grouped into "bucket" records with their own min-version gating, probably to bound record and delta sizes and avoid rewriting one huge drawing record per stroke.
- **Fast path.** When two or more devices have the same board open, Freeform activates an opportunistic GroupActivities session. For one user's iPad and Mac this is a "MeToMe" session; collaborators get a shared one, apparently without needing a FaceTime call. Freeform sends the same encrypted CKRecord payloads (and in-flight gesture "real-time commands") directly to peers through `GroupSessionMessenger`, chunked and versioned. That gives sub-second updates while CloudKit remains the source of truth. "Reliable" vs "unreliable" transfers appear to match GroupSessionMessenger delivery modes (not checked against docs here): unreliable for ephemeral cursor and stroke-preview traffic, reliable for record data.
- **Real-time messages stay end-to-end encrypted.** They are encrypted with keys derived from the CloudKit share ("CloudKit share encryption"), so Apple's relay can't read them. That would match the ADP claim that Freeform collaboration stays E2E when all participants have ADP.
- **Offline edits.** These are local CRDT mutations persisted in SQLite and queued as pending changes in CKSyncEngine state. On reconnect, CKSyncEngine uploads deltas and fetches others; merges are deterministic, so no "conflicted copy" UI is needed.
- **Contrast with iWork.** Apple documents that iWork's real-time collaboration needs document keys on Apple's servers, while Freeform collaboration can stay E2E. That is consistent with a CRDT design where the server only stores and forwards opaque deltas, versus a server-mediated model for iWork. This is an architectural inference, not documented by Apple.

### Gaps
- Exact CloudKit container ID, zone naming, record field names and the server-side semantics of the mergeable-delta SPI (compaction cadence, size limits) are undocumented.
- Whether the opportunistic GroupSession runs for collaborators with no FaceTime call, what transport it uses (IDS or FaceTime relays), and its participant limits weren't confirmed from Apple sources.
- No Apple documentation describes Freeform's conflict policy for non-CRDT fields or for deletes versus concurrent edits (the binary shows tombstones and "pending deletion" handling only).

## 3. How do SharePlay/FaceTime (GroupActivities) and Messages collaboration (WWDC22 Shared with You APIs) integrate with Freeform?

### Takeaway
Freeform was a launch showcase for iOS 16's "Collaboration with Messages" (Dec 2022). It uses the CloudKit flavor of the API (an `NSItemProvider` wrapping a `CKShare`): starting a board share in a Messages thread invites the whole group, and edit activity appears as SharedWithYou "highlight" notices in that thread. FaceTime and SharePlay come in through GroupActivities and TelephonyUtilities: users can start audio or video calls from the Collaborate menu, and the same GroupSession machinery powers the real-time layer (Q2).

### Cited Findings
- "Freeform takes advantage of the new collaboration features in Messages… All members of that thread will be automatically invited to the boards and can begin collaborating immediately. When someone makes an edit, activity updates will show up at the top of the Messages thread." "Users can start a FaceTime call within Freeform by tapping the collaboration button," and "Users can even collaborate with others while on a FaceTime call." — [Apple Newsroom, Dec 13 2022](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/)
- WWDC22 "Enhance collaboration experiences with Messages" (session 10095):
  - Three infrastructures are supported: CloudKit, iCloud Drive and custom.
  - CloudKit adopters register an `NSItemProvider` via `registerCKShare(container:allowedSharingOptions:preparationHandler:)` (create and save the share in the handler) or `registerCKShare(_:container:allowedSharingOptions:)` for an existing share, with `CKAllowedSharingOptions.standard`. SwiftUI uses `CKShareTransferRepresentation`, and `CKSystemSharingUIObserver` observes share saves and stops.
  - `SWCollaborationView` shows participants. Notices are posted via `SWHighlightCenter` with `SWHighlightChangeEvent` (`.edit`), `SWHighlightMentionEvent`, `SWHighlightPersistenceEvent` and `SWHighlightMembershipEvent`.
  - For CloudKit and iCloud Drive, "When someone new is added to the Messages group with a collaboration, the document owner is prompted via a notice to add them to the share."
  - "Collaboration activity is surfaced in Messages conversations and in ongoing FaceTime calls."

  — [WWDC22 10095](https://developer.apple.com/videos/play/wwdc2022/10095/)
- Freeform links SharedWithYou, GroupActivities, CloudSharing, TelephonyUtilities, LinkPresentation and CloudKit. It contains `SWHighlightCenterDelegate`, `highlightCenter`, `postNoticeForHighlightEvent:`, `highlightCenterHighlightsDidChange:` and a `CRLSharedHighlightController.swift` source file. — [Local: Freeform linkage/strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- SharePlay-specific symbols: `CRLBoardGroupActivity` (`com.apple.freeform.CRLBoardGroupActivity`), `CRLBoardGroupActivityProtocol`, `CRLOpportunisticGroupActivity`, `CRLSharePlayRealTimeChangeRecord`, `CRLEncryptSharePlayData`, and analytics `CRLAnalyticsSharePlayJoined`, `CRLAnalyticsSharePlayEnded`, `CRLAnalyticsSharePlaySessionInvalidation`. There are also `3key_So15CKShareMetadataC5valuet` and `CRLCKShareRepresentable` (accepting shares) and "Comparing handle for equivalency. handle=[%@], shareParticipant=[%@]" (mapping call or session participants to CKShare participants). — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- From the Collaborate button you can jump to the Messages conversation or start an Audio or Video call. Boards shared through Messages show who has made updates since you last viewed the board. — [Freeform User Guide 4.0 (macOS 26)](https://support.apple.com/en-ae/guide/freeform/frfm4e6e2c9a6/4.0/mac/26)
- Everyone you share with must be signed in to an Apple Account on iOS 16.2, iPadOS 16.2, macOS 13.1 or later. For collaboration through Messages, you and invitees must turn on iMessage. Permissions can be view-only or can-edit. — [Freeform User Guide (sharing)](https://support.apple.com/en-mo/guide/freeform/frfma5307056b), as summarized by search
- The iPad User Guide says you can see where others are working on a board in real time or follow a participant (example: following someone presenting a design proposal). — [iPad User Guide (iPadOS 17): Share and collaborate](https://support.apple.com/bn-in/guide/ipad/share-and-collaborate-ipadc6d7301e/17.0/ipados/17.0), as summarized by search

### Inferences
- **Messages integration is the CloudKit flavor of the WWDC22 API.** Freeform hands Messages a `CKShare` for the board's zone. Messages then handles invitations and membership changes, which prompt the owner to update the share. Freeform posts `SWHighlightChangeEvent`s for edits, which produce the "activity updates at the top of the Messages thread".
- **FaceTime and SharePlay reuse one transport.** In a FaceTime call, the board GroupActivity (`CRLBoardGroupActivity`) gives participants a GroupSession. Outside calls, Freeform creates "opportunistic" GroupSessions. Either way, edits flow through the same real-time messenger. Participants are always checked against the CKShare (write access), so SharePlay doesn't bypass board permissions.

### Gaps
- No Apple document explicitly describes Freeform's SharePlay mode (the macOS 26 user-guide page doesn't mention SharePlay), or whether a FaceTime call is needed for the fast-sync layer.
- Whether Freeform posts mention, persistence or membership highlight events, beyond change events, isn't confirmed.

## 4. Apple's CRDT history: Notes (protobuf text CRDT), Reminders, PencilKit, iWork's 2016 collaboration; public talks, papers and job listings

### Takeaway
Apple has shipped CRDTs since at least Notes collaboration in iOS 10 (2016). That was an Objective-C generation of CRDTs: Notes' `ICCR*` object CRDTs and the `TT*` "topotext" mergeable string, stored as gzipped protobuf. The same family was reused in Reminders' ReminderKit, and PencilKit drawings carry version vectors and replica managers. Coherence (Swift, generic, Capsule-based) is the next generation, used by Freeform (2022) and by PaperKit, Journal and others. I found no public talk, paper or job listing from Apple that discusses CRDTs.

### Cited Findings
**Notes**
- iOS 10 (2016) added Notes collaboration: owners invite people to view and edit, and others' edits are highlighted in real time. — [Macworld: How to collaborate on notes in iOS 10](https://www.macworld.com/article/228386/how-to-collaborate-on-notes-in-ios-10.html), as summarized by search
- Today "Up to 100 people can collaborate on a note in the Notes app", and locked notes can't be collaborated on (published Sept 23, 2026). — [Apple Support 102462](https://support.apple.com/en-us/102462)
- NotesShared (macOS 27.2) exports two families:
  - Object CRDTs: `ICCRDocument`, `ICCRObject`, `ICCRRegister`, `ICCRRegisterLatest`, `ICCRRegisterGreatest`, `ICCRRegisterLeast`, `ICCRRegisterMultiValue(Least)`, `ICCRSet`, `ICCROrderedSet`, `ICCRTombstoneOrderedSet`, `ICCRDictionary`, `ICCRArray`, `ICCRTree`/`ICCRTreeNode`, `ICCRTuple`, `ICCROneOf`, `ICCRWeakReference`, `ICCRTimestamp`, `ICCRVectorTimestamp`, `ICCRCoder` and `CRTable`.
  - Text CRDTs: `ICTTMergeableString`, `ICTTMergeableAttributedString`, `ICTTVectorTimestamp`, `ICTTVectorMultiTimestamp`, `ICTTMergeableStringVersionedDocument`, `ICTTMergeableWallClockValue`, and undo commands `ICTTMergeableStringUndoEditCommand` etc.

  — [Local: NotesShared exports](file:///System/Library/PrivateFrameworks/NotesShared.framework/NotesShared)
- Notes storage: `NoteStore.sqlite` (Core Data). "The meat of the data is in zlib compressed protobuf blobs" (`ZNOTEDATA.ZDATA` for text, `ZMERGEABLEDATA` for tables and drawings). Note text is a `String` message with the text and `attributeRun` list. "Repeated field 3 of String is a sequence clock, length, attribute clock, tombstone, and children. It forms a DAG." Chunks longer than 1 character implicitly increment the clock per character. The author calls the CRDT "topotext" and suspects it may "order conflicts on a first to sync basis rather than vector clock". — [dunhamsteve/notesutils notes.md](https://github.com/dunhamsteve/notesutils/blob/master/notes.md)
- Notes tables are CRDT objects:
  - `RegisterLatest` ("It's last write wins")
  - `Dictionary`, a last-write-wins map
  - `OrderedSet`, an ordering array plus an `elements` dictionary used to filter deleted items
  - a `TTArray` with UUID attachments

  "Two conflicting moves will also create duplicates in the array"; Apple "appears to handle this by ignoring all but the first instance". Notes drawings have root fields `replicaUUIDs`, `versionVector`, `inks` and `strokes`. — [dunhamsteve/notesutils notes.md](https://github.com/dunhamsteve/notesutils/blob/master/notes.md)
- The forensic parser's schema includes `MergableDataProto`, `MergableDataObject` (`version`), `MergeableDataObjectData` (entries, `mergeable_data_object_key_item`, `type_item`, `uuid_item`), `MergeableDataObjectEntry` (`register_latest`, `list`, `dictionary`, `note`, `custom_map`, `ordered_set`), `ObjectID`, `OrderedSet` and `Note` (`note_text = 2`, `attribute_run = 5`). — [apple_cloud_notes_parser notestore.proto](https://github.com/threeplanetssoftware/apple_cloud_notes_parser/blob/master/proto/notestore.proto)
- Simon Willison (Dec 9, 2021), citing Dunham's work: Notes' complexity "stems from Apple's use of CRDT's to support seamless multiple edits from different devices". — [Simon Willison link blog](https://feeds.simonwillison.net/2021/Dec/9/notes-on-notesapp/), as summarized by search
- Cider edits Notes through `NotesShared.framework`'s `ICTTMergeableString` ("CRDT attributed string — the core editing engine"). It then posts the Darwin notification Notes uses, so that Notes.app "merges the change, and queues a CloudKit upload". Requires macOS 12+. — [A-dub/cider](https://github.com/A-dub/cider)

**Reminders**
- ReminderKit exports the same family under different prefixes: `CRDocument`, `CRObject`, `CRRegisterLatest`, `CRRegisterMultiValue(Least)`, `CRSet`, `CRTombstoneOrderedSet`, `CRVectorTimestamp`, `CRCoder`, `TTMergeableAttributedString`, `TTVectorTimestamp`, `REMCRMergeableOrderedSet`, `REMCRMergeableStringDocument`, `REMReplicaManager`, `REMReplicaIDSource`, `REMCRUndo`. — [Local: ReminderKit exports](file:///System/Library/PrivateFrameworks/ReminderKit.framework/ReminderKit)
- Reminders' `remindd` runs "a custom CloudKit sync engine, not `NSPersistentCloudKitContainer`" with "CRDT-style vector clocks for field-level conflict resolution". List records store a JSON token map (`ZRESOLUTIONTOKENMAP_V3_JSONDATA`) whose entries (for example `reminderIDsMergeableOrdering`) carry `counter`, `modificationTime` and `replicaID`. Membership JSON has `minimumSupportedVersion` (`20230430`). Direct SQLite inserts "never sync". — [remi: APPLE_REMINDERS_INTERNALS.md](https://github.com/mattheworiordan/remi/blob/main/docs/APPLE_REMINDERS_INTERNALS.md); README: "Sections sync to iCloud via CRDT vector clocks" — [mattheworiordan/remi](https://github.com/mattheworiordan/remi)

**PencilKit**
- PencilKit exports `PKReplicaManager`, `PKReplicaEntry`, `PKVectorTimestamp`, `PKVectorMultiTimestamp`, `PKVersionedDocument`, `PKDrawingVersionedDocument` and `PKContentVersionUtility`. — [Local: PencilKit exports](file:///System/Library/Frameworks/PencilKit.framework/PencilKit)

**iWork**
- Real-time collaboration in Pages, Numbers and Keynote was announced Sept 7, 2016 and shipped as a beta in Sept 2016, across Mac, iOS and iCloud.com, with multiple cursors and an editor list. — [MacRumors, Sept 13 2016](https://www.macrumors.com/2016/09/13/apple-iwork-real-time-collaboration-update/); [TechCrunch, Sept 7 2016](https://techcrunch.com/2016/09/07/apple-takes-on-google-microsoft-with-iworks-real-time-collaboration/amp/)
- iWork collaboration doesn't support ADP; its "document encryption keys are uploaded to Apple's servers". — [Apple Platform Security: ADP](https://support.apple.com/guide/security/advanced-data-protection-for-icloud-sec973254c5f/web)
- Freeform links iWork-lineage frameworks `TSFundamentals`, `TSUtility`, `TSGeometry`, `TSFeatureFlags`, `TSContentLanguage` and `TSAccessibility`. — [Local: Freeform linkage](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

**Public statements, talks and jobs**
- Apple's only public sync-related statement about Freeform found is the WWDC23 CKSyncEngine line ("…including the Freeform app"). — [WWDC23 10188](https://developer.apple.com/videos/play/wwdc2023/10188/)
- Job listings: searches found no Apple posting naming CRDTs. The closest is a "Software Engineer, Creativity Apps" role seeking "hands-on experience with media management, collaboration, persistence, or syncing". — [Apple Jobs: Software Engineer, Creativity Apps](https://jobs.apple.com/en-us/details/200625233-0836/software-engineer-creativity-apps)
- Conceptual background: the 2019 Ink & Switch essay (co-written by Martin Kleppmann) proposes "local-first software" and names CRDTs as a foundational technology. It doesn't describe Apple's implementation. — [Ink & Switch: Local-first software](https://inkandswitch.com/local-first/)

### Inferences
- **Three generations.**
  1. **Notes/Reminders "CR + TT"** (ObjC, about 2016 onward): explicit `ICCR*`/`CR*` classes, vector timestamps, tombstone ordered sets, and a text CRDT whose DAG-of-substrings design resembles RGA or causal-tree families.
  2. **PencilKit** versioned drawings with replica managers (2019+).
  3. **Coherence** (Swift, generic, delta-state, Capsule-scoped, with a CloudKit mergeable-delta bridge), probably introduced quietly around iOS 13 and carrying Freeform from 2022.

  The `TT`/`CR` naming persisted across Notes, Reminders and PencilKit, which suggests a shared internal library before Coherence.
- **Freeform's split comes from Notes and iWork.** Freeform inherits iWork's rendering and model ancestry (`TS*` frameworks) but not iWork's server-key collaboration model; for sync it follows the Notes CRDT tradition. Because iWork's keys must be on Apple's servers, iWork collaboration probably relies on server-side processing (OT or similar). That isn't publicly confirmed.

### Gaps
- No public talk, paper, blog post or patent-free primary source by Apple engineers explaining Apple's CRDTs was found. Patents and named people are covered by other researchers.
- iWork's 2016 collaboration algorithm (OT vs other) has no public primary source.
- Exactly when Notes adopted the CR/TT CRDTs (iOS 9's Notes rewrite vs iOS 10's collaboration), and when Reminders adopted them (likely iOS 13's Reminders rebuild), weren't verified.

## 5. Documented limits and problems: sync bugs, board size, the 100-collaborator cap, cross-version compatibility

### Takeaway
Apple documents a 100-collaborator cap, OS minimums (iOS/iPadOS 16.2, macOS 13.1), the iMessage requirement for Messages-based sharing, and ADP caveats. It documents no board-size limit. Freeform handles cross-version compatibility with a "MinRequiredVersion" scheme (full fidelity vs "good enough" fidelity) that can degrade or lock boards, folders and real-time messages from newer versions. Users have reported sync failures since launch: Mac-to-iOS one-way sync, shared boards stuck "finishing iCloud syncing" for weeks, drawings not syncing, and boards vanishing when iCloud is toggled.

### Cited Findings
**Documented limits**
- Collaborator cap: "With the ability to work with up to 100 collaborators in the same board". — [Apple Newsroom, Dec 13 2022](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/). Notes has the same 100-person cap. — [Apple Support 102462](https://support.apple.com/en-us/102462)
- Requirements: iOS 16.2, iPadOS 16.2 or macOS 13.1+ for everyone, and iMessage on for Messages collaboration. — [Freeform User Guide (sharing)](https://support.apple.com/en-mo/guide/freeform/frfma5307056b), as summarized by search
- ADP caveats: E2E only if all participants have ADP; "Send a Copy" links store the board unencrypted while the link is active. — [Apple Support 102651](https://support.apple.com/en-us/102651)

**Cross-version compatibility in the binary**
- Schema columns: `MinRequiredVersionForGoodEnoughFidelity` added to the boards and board-items tables, plus `…ForBucket` and `…ForItems` on the freehand-drawing-buckets table. Settings and log strings: `AllowMinRequiredVersionForGoodEnoughFidelityToSaveToCloudKit`, `computedMinRequiredVersionForFullFidelity`, `computedMinRequiredVersionMakesBoardUnsupported`, "Invalid minRequiredVersion from remote record. Expected a UInt64", and "BestEffort extraction of minRequiredVersions for freehandDrawing bucket…". — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- User-facing messages: "This board uses features from a newer version of Freeform and may look different…"; "This board was edited in a newer version of Freeform and has unsupported features. To resume editing, you…"; "…can't be downloaded because it was edited in a newer version of Freeform and has unsupported content"; "This folder is unsupported because it was edited in a newer version of Freeform… You can still edit supported boards inside this folder." Real-time messages from newer versions are dropped (see Q2). — [Local: Freeform strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Coherence-level guards: `CRCodingError.incompatibleCoherenceFormatTooNew`/`TooOld`/`incompatibleUserFormat`, `allowedAppFormats`/`writableAppFormats`, and `Unknown` cases in tagged unions. — [Local: Coherence exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- PaperKit exposes the analogous public mechanism, `FeatureSet` (`contentVersion`, `.version1`, `.latest`) and `removeContentUnsupported(by:)`. — [Local: PaperKit swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface)

**Reported sync problems (Apple Community, mostly 2023, one 2025)**
- Changes from Mac not reaching iOS: "Freeform not syncing across ipad, iphone and Mac". — [Apple Community 254485610](https://discussions.apple.com/thread/254485610)
- A shared board stuck on "wait a minute to finish iCloud syncing" for weeks: "Freeform doesn't sync shared boards completely". — [Apple Community 254466312](https://discussions.apple.com/thread/254466312)
- Missing boards: "Freeform board missing and not synced". — [Apple Community 254494746](https://discussions.apple.com/thread/254494746)
- Drawings: "Handwritings and drawings in Freeform not syncing properly to my device". — [Apple Community 254545902](https://discussions.apple.com/thread/254545902?page=2)
- Workarounds reported by users (anecdotal): toggling iCloud sync (boards disappeared from the Mac when iCloud was turned off), duplicating a stuck board, restoring the container folder from Time Machine. — same threads, as summarized by search

**Third-party tooling fragility**
- Formats are private and "can change with any Freeform or OS update". — [can1357/libfreeform](https://github.com/can1357/libfreeform)
- One converter was "Tested on one local macOS Freeform store", and ink, tables and media are partial. — [apendix123/freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)
- A Notes Paper decoder failed on about 5% of bundles, and its shim is tied to the "macOS 26 Tahoe ABI". — [chrisns/apple-notes-to-obsidian](https://github.com/chrisns/apple-notes-to-obsidian)

### Inferences
- **Why gating is needed.** Old clients can still merge CRDT deltas whose element types they don't understand, because unknown fields are preserved. They can't render them, hence the "good enough fidelity" vs "full fidelity" thresholds per board, item and drawing bucket. That lets mixed-version collaborators keep editing safely, and blocks editing only when an old client could corrupt semantics.
- **Likely causes of the 2022–2023 sync complaints.** Eventual-consistency layers (CloudKit push and fetch scheduling via CKSyncEngine's system scheduler, iCloud account state, quota, as seen in `CRLCloudQuotaMessagingObserver`) can delay convergence even when merging itself is conflict-free. No Apple post-mortem exists.

### Gaps
- No documented board-size, item-count or asset-size limits were found.
- No Apple release notes were found that tie specific Freeform sync fixes to OS versions.
- The participant cap for the real-time GroupSession layer, as opposed to the 100-person CKShare cap, is unknown.
