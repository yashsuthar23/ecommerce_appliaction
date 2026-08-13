import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../controller/banner_controller.dart';
import '../controller/category_controller.dart';
import '../Controller/flash_sale_controller.dart';

import 'beauty_screen.dart';
import 'clothes_screen.dart';
import 'electronics_screen.dart';
import 'flash_sale_screen.dart';
import 'garden_screen.dart';
import 'medicine_health_screen.dart';
import 'notification_screen.dart';
import 'sports_entertainment_screen.dart';
import 'vehicle_accessories_screen.dart';
import 'website_services_screen.dart';
import 'women_clothes_screen.dart';
import 'all_products_screen.dart';

// ================================================================
// fix this screen:-
//
// E:\Flutter\sdk\flutter\bin\flutter.bat --no-color run --machine --track-widget-creation --device-id=adb-RZCX90SNGBJ-8RIzPA._adb-tls-connect._tcp --start-paused --dart-define=flutter.inspector.structuredErrors=true --devtools-server-address=http://127.0.0.1:9100 lib\View\main.dart
// Error 1 retrieving device properties for SM A156E:
// adb.exe: device 'adb-RZCX90SNGBJ-8RIzPA' not found
//
// Launching lib\View\main.dart on SM A156E (wireless) in debug mode...
// Running Gradle task 'assembleDebug'...
// √ Built build\app\outputs\flutter-apk\app-debug.apk
// Installing build\app\outputs\flutter-apk\app-debug.apk...
// D/FlutterJNI( 7910): Beginning load of flutter...
// D/FlutterJNI( 7910): flutter (null) was loaded normally!
// I/flutter ( 7910): [IMPORTANT:flutter/shell/platform/android/android_context_vk_impeller.cc(62)] Using the Impeller rendering backend (Vulkan).
// D/FlutterGeolocator( 7910): Attaching Geolocator to activity
// D/FlutterRenderer( 7910): Width is zero. 0,0
// D/FlutterGeolocator( 7910): Creating service.
// D/FlutterGeolocator( 7910): Binding to location service.
// D/FlutterRenderer( 7910): Width is zero. 0,0
// D/FlutterRenderer( 7910): Width is zero. 0,0
// D/FlutterJNI( 7910): Sending viewport metrics to the engine.
// D/FlutterGeolocator( 7910): Geolocator foreground service connected
// D/FlutterGeolocator( 7910): Initializing Geolocator services
// D/FlutterGeolocator( 7910): Flutter engine connected. Connected engine count 1
// D/FlutterJNI( 7910): Sending viewport metrics to the engine.
// Debug service listening on ws://127.0.0.1:60856/JseMcqETKuo=/ws
// Syncing files to device SM A156E (wireless)...
// I/rce_appliaction( 7910): Compiler allocated 5313KB to compile void android.view.ViewRootImpl.performTraversals()
// [GETX] Instance "CartController" has been created
// [GETX] Instance "CartController" has been initialized
// [GETX] Instance "ProfileController" has been created
// [GETX] Instance "ProfileController" has been initialized
// [GETX] Instance "WishlistController" has been created
// [GETX] Instance "WishlistController" has been initialized
// [GETX] Instance "OrderController" has been created
// [GETX] Instance "OrderController" has been initialized
// [GETX] Instance "AddressController" has been created
// [GETX] Instance "AddressController" has been initialized
// [GETX] Instance "GetMaterialController" has been created
// [GETX] Instance "GetMaterialController" has been initialized
// I/BLASTBufferQueue( 7910): [5dcdadd SurfaceView[com.example.ecommerce_appliaction/com.example.ecommerce_appliaction.MainActivity]@0#1](f:0,a:0,s:0) onFrameAvailable the first frame is available
// I/GrallocExtra( 7910): gralloc_extra_query:is_SW3D 0
// I/BLASTBufferQueue( 7910): [5dcdadd SurfaceView[com.example.ecommerce_appliaction/com.example.ecommerce_appliaction.MainActivity]@0#1](f:0,a:1,s:0) acquireNextBufferLocked size=1080x2340 mFrameNumber=1 applyTransaction=true mTimestamp=265753981023455(auto) mPendingTransactions.size=0 graphicBufferId=33973191311370 transform=0
// D/rce_appliaction( 7910): Can't load libmbrainSDK
// D/rce_appliaction( 7910): initMbrain failed
// I/rce_appliaction( 7910): Background concurrent mark compact GC freed 2956KB AllocSpace bytes, 10(312KB) LOS objects, 65% free, 3202KB/9346KB, paused 194us,17.844ms total 133.187ms
// [GETX] REPLACE ROUTE /
// [GETX] NEW ROUTE null
// I/Choreographer( 7910): Skipped 291 frames!  The application may be doing too much work on its main thread.
// I/SurfaceView( 7910): 98360029 finishedDrawing
// [GETX] Instance "BannerController" has been created
// [GETX] Instance "BannerController" has been initialized
// [GETX] Instance "CategoryController" has been created
// [GETX] Instance "CategoryController" has been initialized
// [GETX] Instance "ProductController" has been created
// [GETX] Instance "ProductController" has been initialized
// [GETX] Instance "FlashSaleController" has been created
// [GETX] Instance "FlashSaleController" has been initialized
// [GETX] Instance "WalletController" has been created
// [GETX] Instance "WalletController" has been initialized
// [GETX] Instance "SearchController" has been created
// [GETX] Instance "SearchController" has been initialized
// I/Choreographer( 7910): Skipped 277 frames!  The application may be doing too much work on its main thread.
// I/BLASTBufferQueue_Java( 7910): update, w= 1080 h= 2340 mName = VRI[MainActivity]@c450bbd mNativeObject= 0xb4000078920b6000 sc.mNativeObject= 0xb400007892121a00 format= -3 caller= android.view.ViewRootImpl.updateBlastSurfaceIfNeeded:3592 android.view.ViewRootImpl.relayoutWindow:11813 android.view.ViewRootImpl.performTraversals:4840 android.view.ViewRootImpl.doTraversal:3959 android.view.ViewRootImpl$TraversalRunnable.run:13034 android.view.Choreographer$CallbackRecord.run:1961
// I/VRI[MainActivity]@c450bbd( 7910): Relayout returned: old=(0,0,1080,2340) new=(0,0,1080,2340) relayoutAsync=false req=(1080,2340)0 dur=17 res=0x1 s={true 0xb400007892146d00} ch=false seqId=0
// I/VRI[MainActivity]@c450bbd( 7910): updateBoundsLayer: t=android.view.SurfaceControl$Transaction@45dfe41 sc=Surface(name=Bounds for - com.example.ecommerce_appliaction/com.example.ecommerce_appliaction.MainActivity@0#86384)/@0x6c33fe6 frame=1
// D/VRI[MainActivity]@c450bbd( 7910): reportNextDraw android.view.ViewRootImpl.performTraversals:5507 android.view.ViewRootImpl.doTraversal:3959 android.view.ViewRootImpl$TraversalRunnable.run:13034 android.view.Choreographer$CallbackRecord.run:1961 android.view.Choreographer$CallbackRecord.run:1970
// D/VRI[MainActivity]@c450bbd( 7910): Setup new sync=wmsSync-VRI[MainActivity]@c450bbd#1
// I/VRI[MainActivity]@c450bbd( 7910): Creating new active sync group VRI[MainActivity]@c450bbd#2
// D/VRI[MainActivity]@c450bbd( 7910): Draw frame after cancel
// D/VRI[MainActivity]@c450bbd( 7910): registerCallbacksForSync syncBuffer=false
// D/SurfaceView( 7910): 98360029 updateSurfacePosition RenderWorker, frameNr = 1, position = [0, 0, 1080, 2340] surfaceSize = 1080x2340
// I/SV[98360029 MainActivity]( 7910): uSP: rtp = Rect(0, 0 - 1080, 2340) rtsw = 1080 rtsh = 2340
// I/SV[98360029 MainActivity]( 7910): onSSPAndSRT: pl = 0 pt = 0 sx = 1.0 sy = 1.0
// I/SV[98360029 MainActivity]( 7910): aOrMT: VRI[MainActivity]@c450bbd t = android.view.SurfaceControl$Transaction@9737472 fN = 1 android.view.SurfaceView.-$$Nest$mapplyOrMergeTransaction:0 android.view.SurfaceView$SurfaceViewPositionUpdateListener.positionChanged:2029 android.graphics.RenderNode$CompositePositionUpdateListener.positionChanged:401
// I/VRI[MainActivity]@c450bbd( 7910): mWNT: t=0xb400007892047a00 mBlastBufferQueue=0xb4000078920b6000 fn= 1 HdrRenderState mRenderHdrSdrRatio=1.0 caller= android.view.SurfaceView.applyOrMergeTransaction:1960 android.view.SurfaceView.-$$Nest$mapplyOrMergeTransaction:0 android.view.SurfaceView$SurfaceViewPositionUpdateListener.positionChanged:2029
// D/VRI[MainActivity]@c450bbd( 7910): Received frameDrawingCallback syncResult=0 frameNum=1.
// I/VRI[MainActivity]@c450bbd( 7910): mWNT: t=0xb40000789f8d4400 mBlastBufferQueue=0xb4000078920b6000 fn= 1 HdrRenderState mRenderHdrSdrRatio=1.0 caller= android.view.ViewRootImpl$12.onFrameDraw:15561 android.view.ThreadedRenderer$1.onFrameDraw:751 <bottom of call stack>
// I/VRI[MainActivity]@c450bbd( 7910): Setting up sync and frameCommitCallback
// I/BLASTBufferQueue( 7910): [VRI[MainActivity]@c450bbd#0](f:0,a:0,s:0) onFrameAvailable the first frame is available
// I/BLASTBufferQueue( 7910): [VRI[MainActivity]@c450bbd#0](f:0,a:1,s:0) acquireNextBufferLocked size=1080x2340 mFrameNumber=1 applyTransaction=true mTimestamp=265757416539455(auto) mPendingTransactions.size=0 graphicBufferId=33973191311377 transform=0
// I/VRI[MainActivity]@c450bbd( 7910): Received frameCommittedCallback lastAttemptedDrawFrameNum=1 didProduceBuffer=true
// D/HWUI    ( 7910): CFMS:: SetUp Pid : 7910    Tid : 7960
// D/VRI[MainActivity]@c450bbd( 7910): reportDrawFinished seqId=0
// I/HWUI    ( 7910): Davey! duration=3149ms; Flags=1, FrameTimelineVsyncId=128448659, IntendedVsync=265754269720394, Vsync=265757347538583, InputEventId=0, HandleInputStart=265757349715147, AnimationStart=265757349716993, PerformTraversalsStart=265757349717839, DrawStart=265757373269224, FrameDeadline=265754280831505, FrameStartTime=265757349066147, FrameInterval=11111257, WorkloadTarget=11111111, SyncQueued=265757376201532, SyncStart=265757376467993, IssueDrawCommandsStart=265757384425532, SwapBuffers=265757412863147, FrameCompleted=265757419053839, DequeueBufferDuration=6568308, QueueBufferDuration=2228615, GpuCompleted=265757417274455, SwapBuffersCompleted=265757419053839, DisplayPresentTime=511237986257, CommandSubmissionCompleted=265757412863147,
// D/WindowOnBackDispatcher( 7910): setTopOnBackInvokedCallback (unwrapped): io.flutter.embedding.android.FlutterActivity$1@81f9b1
// D/WindowOnBackDispatcher( 7910): setTopOnBackInvokedCallback (unwrapped): android.app.Activity$$ExternalSyntheticLambda0@41e590a
// D/VRI[MainActivity]@c450bbd( 7910): mThreadedRenderer.initializeIfNeeded()#2 mSurface={isValid=true 0xb400007892146d00}
// D/InputMethodManagerUtils( 7910): startInputInner - Id : 0
// I/InputMethodManager( 7910): startInputInner - IInputMethodManagerGlobalInvoker.startInputOrWindowGainedFocus
// D/InsetsController( 7910): hide(ime())
// I/ImeTracker( 7910): com.example.ecommerce_appliaction:28242a00: onCancelled at PHASE_CLIENT_ALREADY_HIDDEN
// D/InputTransport( 7910): Input channel constructed: 'ClientS', fd=222
// I/flutter ( 7910): PROFILE STATUS => 200
// I/flutter ( 7910): PROFILE BODY => {"status":true,"message":"User profile","data":{"id":86,"first_name":"Parul","last_name":"Mevada","phone":"8980648486","email":"parulmevada34b@gmail.com","photo":null,"email_token":null,"ship_address1":"Naranpura","ship_address2":null,"ship_zip":"380013","ship_city":"Ahmedabad","ship_country":"India","ship_company":null,"bill_address1":"Naranpura","bill_address2":null,"bill_zip":"380013","bill_city":"Ahmedabad","bill_country":"India","bill_company":null,"created_at":"2026-08-10T12:43:10.000000Z","updated_at":"2026-08-10T12:43:10.000000Z","state_id":null,"email_verify":0}}
// I/flutter ( 7910): PROFILE LOADED => Parul Mevada
// I/flutter ( 7910): PROFILE FIELDS => first:'Parul' last:'Mevada' phone:'8980648486' photo:''
// I/VRI[MainActivity]@c450bbd( 7910): call setFrameRateCategory for touch hint category=high hint, reason=touch, vri=VRI[MainActivity]@c450bbd
// [GETX] GOING TO ROUTE /AllCategoriesScreen
// I/Choreographer( 7910): Skipped 48 frames!  The application may be doing too much work on its main thread.
// D/WindowOnBackDispatcher( 7910): setTopOnBackInvokedCallback (unwrapped): io.flutter.embedding.android.FlutterActivity$1@81f9b1
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// I/VRI[MainActivity]@c450bbd( 7910): call setFrameRateCategory for touch hint category=no preference, reason=boost timeout, vri=VRI[MainActivity]@c450bbd
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// I/VRI[MainActivity]@c450bbd( 7910): call setFrameRateCategory for touch hint category=high hint, reason=touch, vri=VRI[MainActivity]@c450bbd
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// [GETX] CLOSE TO ROUTE /AllCategoriesScreen
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// E/flutter ( 7910): [ERROR:flutter/impeller/entity/contents/contents.cc(119)] Break on 'ImpellerValidationBreak' to inspect point of failure: Contents::SetInheritedOpacity should never be called when Contents::CanAcceptOpacity returns false.
// D/WindowOnBackDispatcher( 7910): setTopOnBackInvokedCallback (unwrapped): android.app.Activity$$ExternalSyntheticLambda0@41e590a
// I/VRI[MainActivity]@c450bbd( 7910): call setFrameRateCategory for touch hint category=no preference, reason=boost timeout, vri=VRI[MainActivity]@c450bbd
// SHARED CATEGORY -> ICON MAPPING
// (previously duplicated in both the screen state and the card widget)
// ================================================================
IconData categoryIconFor(String name) {
  switch (name.toLowerCase()) {
    case "web themes & templates":
      return Icons.language_rounded;

    case "medicine & health care":
      return Icons.health_and_safety_rounded;

    case "home & garden":
      return Icons.cottage_rounded;

    case "sports & entertainment":
      return Icons.sports_basketball_rounded;

    case "vehicles & accessories":
      return Icons.directions_car_rounded;

    case "beauty & personal care":
      return Icons.spa_rounded;

    case "electronics":
      return Icons.devices_rounded;

    case "men clothing":
      return Icons.man_rounded;

    case "women clothing":
      return Icons.woman_rounded;

    default:
      return Icons.widgets_rounded;
  }
}

class AllCategoriesScreen extends StatefulWidget {
  const AllCategoriesScreen({super.key});

  @override
  State<AllCategoriesScreen> createState() => _AllCategoriesScreenState();
}

class _AllCategoriesScreenState extends State<AllCategoriesScreen>
    with TickerProviderStateMixin {
  static const Color primary = Color(0xFF19D3C5);
  static const Color darkBg = Color(0xFF062B3A);
  static const Color cardBg = Color(0xFF1B4B59);
  static const Color accentYellow = Color(0xFFFFD700);

  final BannerController bannerController = Get.put(BannerController());
  final CategoryController categoryController = Get.put(CategoryController());
  final FlashSaleController flashSaleController = Get.put(
    FlashSaleController(),
  );

  final PageController pageController = PageController(viewportFraction: 0.92);

  final TextEditingController searchController = TextEditingController();

  int currentPage = 0;
  Timer? bannerTimer;

  String searchQuery = '';

  // ============================================================
  // VOICE SEARCH
  // ============================================================
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;

  late AnimationController _pageAnimationController;

  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  late Animation<double> _searchFade;
  late Animation<Offset> _searchSlide;

  late Animation<double> _bannerFade;
  late Animation<double> _bannerScale;

  late Animation<double> _dealFade;
  late Animation<Offset> _dealSlide;

  late Animation<double> _categoryTitleFade;
  late Animation<Offset> _categoryTitleSlide;

  @override
  void initState() {
    super.initState();

    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _headerFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.0, 0.22, curve: Curves.easeOut),
    );

    _headerSlide =
        Tween<Offset>(begin: const Offset(0, -0.35), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _pageAnimationController,
            curve: const Interval(0.0, 0.22, curve: Curves.easeOutCubic),
          ),
        );

    _searchFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.12, 0.38, curve: Curves.easeOut),
    );

    _searchSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(0.12, 0.38, curve: Curves.easeOutCubic),
      ),
    );

    _bannerFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.25, 0.55, curve: Curves.easeOut),
    );

    _bannerScale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(0.25, 0.55, curve: Curves.easeOutBack),
      ),
    );

    _dealFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.40, 0.68, curve: Curves.easeOut),
    );

    _dealSlide = Tween<Offset>(begin: const Offset(0, 0.20), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(0.40, 0.68, curve: Curves.easeOutCubic),
      ),
    );

    _categoryTitleFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.55, 0.80, curve: Curves.easeOut),
    );

    _categoryTitleSlide =
        Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _pageAnimationController,
            curve: const Interval(0.55, 0.80, curve: Curves.easeOutCubic),
          ),
        );

    _pageAnimationController.forward();

    startAutoSlider();
    _initSpeech();
  }

  // ------------------------------------------------------------
  // Initialize speech recognizer once. Mic permission is requested
  // automatically by the plugin on first use (Android/iOS). Make sure
  // the RECORD_AUDIO permission (Android) and NSMicrophoneUsageDescription
  // + NSSpeechRecognitionUsageDescription (iOS Info.plist) are added.
  // ------------------------------------------------------------
  Future<void> _initSpeech() async {
    try {
      _speechAvailable = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;

          if (status == 'done' || status == 'notListening') {
            setState(() {
              _isListening = false;
            });
          }
        },
        onError: (error) {
          if (!mounted) return;

          setState(() {
            _isListening = false;
          });

          Get.snackbar(
            "Voice Search",
            "Couldn't hear that. Please try again.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: cardBg,
            colorText: Colors.white,
          );
        },
      );
    } catch (_) {
      _speechAvailable = false;
    }

    if (mounted) setState(() {});
  }

  Future<void> _toggleVoiceSearch() async {
    if (!_speechAvailable) {
      Get.snackbar(
        "Voice Search Unavailable",
        "Please enable microphone permission to use voice search.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: cardBg,
        colorText: Colors.white,
      );
      return;
    }

    if (_isListening) {
      await _speech.stop();
      setState(() {
        _isListening = false;
      });
      return;
    }

    setState(() {
      _isListening = true;
    });

    await _speech.listen(
      onResult: (result) {
        if (!mounted) return;

        final recognized = result.recognizedWords;

        searchController.text = recognized;
        searchController.selection = TextSelection.fromPosition(
          TextPosition(offset: recognized.length),
        );

        setState(() {
          searchQuery = recognized.trim().toLowerCase();
        });

        if (result.finalResult) {
          setState(() {
            _isListening = false;
          });
        }
      },
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      cancelOnError: true,
      listenMode: stt.ListenMode.search,
    );
  }

  void startAutoSlider() {
    bannerTimer?.cancel();

    bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;

      final sliders = bannerController.bannerModel?.data.sliders ?? [];

      if (sliders.length <= 1) return;

      final nextPage = (currentPage + 1) % sliders.length;

      if (pageController.hasClients) {
        pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 750),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    _pageAnimationController.reset();
    _pageAnimationController.forward();

    startAutoSlider();

    setState(() {});
  }

  @override
  void dispose() {
    bannerTimer?.cancel();
    pageController.dispose();
    searchController.dispose();
    _pageAnimationController.dispose();
    if (_isListening) {
      _speech.stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF051E2B), Color(0xFF083344), Color(0xFF0B4654)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: _headerSlide,
                  child: _topBar(),
                ),
              ),

              Expanded(
                child: RefreshIndicator(
                  color: primary,
                  backgroundColor: darkBg,
                  onRefresh: _handleRefresh,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),

                            FadeTransition(
                              opacity: _searchFade,
                              child: SlideTransition(
                                position: _searchSlide,
                                child: _searchBarBlock(),
                              ),
                            ),

                            const SizedBox(height: 20),

                            FadeTransition(
                              opacity: _bannerFade,
                              child: ScaleTransition(
                                scale: _bannerScale,
                                child: _banner(),
                              ),
                            ),

                            const SizedBox(height: 24),

                            FadeTransition(
                              opacity: _dealFade,
                              child: SlideTransition(
                                position: _dealSlide,
                                child: _dealOfTheDaySection(),
                              ),
                            ),

                            const SizedBox(height: 24),

                            FadeTransition(
                              opacity: _categoryTitleFade,
                              child: SlideTransition(
                                position: _categoryTitleSlide,
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 20),
                                  child: Text(
                                    "Shop by Category",
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            _categoryGrid(),

                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SEARCH BAR
  // ============================================================

  Widget _searchBarBlock() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _isListening
                ? primary.withOpacity(0.6)
                : Colors.white.withOpacity(0.08),
          ),
        ),
        child: TextField(
          controller: searchController,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: InputBorder.none,
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: primary,
              size: 24,
            ),
            hintText: _isListening
                ? "Listening..."
                : "Search brands, categories, products...",
            hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (searchQuery.isNotEmpty)
                  IconButton(
                    splashRadius: 18,
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white60,
                      size: 20,
                    ),
                    onPressed: () {
                      searchController.clear();

                      setState(() {
                        searchQuery = '';
                      });
                    },
                  ),
                IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      _isListening
                          ? Icons.mic_rounded
                          : Icons.mic_none_rounded,
                      key: ValueKey(_isListening),
                      color: _isListening ? primary : Colors.white70,
                    ),
                  ),
                  onPressed: _toggleVoiceSearch,
                ),
              ],
            ),
          ),
          onChanged: (value) {
            setState(() {
              searchQuery = value.trim().toLowerCase();
            });
          },
        ),
      ),
    );
  }

  // ============================================================
  // DEAL OF THE DAY
  // ============================================================

  Widget _dealOfTheDaySection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF165A6E), Color(0xFF104454)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: primary.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          "LIMITED TIME",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Obx(
                            () => Text(
                          "Ends in: ${flashSaleController.formattedTime}",
                          style: const TextStyle(
                            color: accentYellow,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Mega Sale Live! 🔥",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Get up to 60% off on premium devices, apparel, and lifestyle items.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Obx(
                  () => AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: flashSaleController.isFlashSaleRunning
                    ? ElevatedButton(
                  key: const ValueKey("grab_now"),
                  onPressed: () {
                    Get.to(() => FlashSaleProductScreen());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    "Grab Now",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                )
                    : const SizedBox(key: ValueKey("empty_grab")),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _topBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          _animatedPressButton(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(.08)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),

          const SizedBox(width: 16),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Categories",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Discover absolute best deals today",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),

          _animatedPressButton(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              );
            },
            child: Stack(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(.35),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.notifications_outlined,
                    color: Colors.black87,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 12,
                  child: _popAnimation(
                    child: Container(
                      height: 10,
                      width: 10,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BANNER
  // ============================================================

  Widget _banner() {
    return Obx(() {
      if (bannerController.isLoading.value) {
        return const SizedBox(
          height: 220,
          child: Center(child: CircularProgressIndicator(color: primary)),
        );
      }

      final sliders = bannerController.bannerModel?.data.sliders ?? [];

      if (sliders.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        children: [
          SizedBox(
            height: 210,
            child: PageView.builder(
              controller: pageController,
              itemCount: sliders.length,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (value) {
                if (!mounted) return;

                setState(() {
                  currentPage = value;
                });
              },
              itemBuilder: (context, index) {
                final item = sliders[index];

                return AnimatedBuilder(
                  animation: pageController,
                  builder: (context, child) {
                    double page = currentPage.toDouble();

                    if (pageController.hasClients &&
                        pageController.position.haveDimensions) {
                      page = pageController.page ?? currentPage.toDouble();
                    }

                    final difference = (page - index).abs();

                    final scale = (1 - (difference * 0.06)).clamp(0.94, 1.0);
                    final opacity = (1 - (difference * 0.25)).clamp(0.72, 1.0);

                    return Transform.scale(
                      scale: scale,
                      child: Opacity(opacity: opacity, child: child),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.28),
                          blurRadius: 14,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildBannerImage(item.photo.toString()),

                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomLeft,
                                end: Alignment.topRight,
                                stops: const [0.0, 0.45, 0.75, 1.0],
                                colors: [
                                  Colors.black.withOpacity(.85),
                                  Colors.black.withOpacity(.45),
                                  Colors.black.withOpacity(.12),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),

                          Positioned(
                            left: 22,
                            right: 20,
                            bottom: 20,
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey('${item.title}_$index'),
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 550),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 18 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (item.title.toString().isNotEmpty)
                                    Text(
                                      item.title.toString(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        height: 1.1,
                                      ),
                                    ),

                                  if (item.details.toString().isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      item.details.toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(.88),
                                        fontSize: 12,
                                        height: 1.35,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildBannerImage(String imageUrl) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) {
          return child;
        }

        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          child: child,
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return Container(
          color: cardBg,
          child: const Center(
            child: SizedBox(
              height: 26,
              width: 26,
              child: CircularProgressIndicator(
                color: primary,
                strokeWidth: 2.5,
              ),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: cardBg,
          child: const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 42,
              color: Colors.white38,
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // CATEGORY GRID
  // ============================================================

  Widget _categoryGrid() {
    return Obx(() {
      if (categoryController.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(child: CircularProgressIndicator(color: primary)),
        );
      }

      if (categoryController.categoryList.isEmpty) {
        return _animatedEmptyState(
          const Text(
            "No Categories Found",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        );
      }

      final categories = [...categoryController.categoryList]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

      final filteredCategories = searchQuery.isEmpty
          ? categories
          : categories
          .where((c) => c.name.toLowerCase().contains(searchQuery))
          .toList();

      if (filteredCategories.isEmpty) {
        return _animatedEmptyState(
          Text(
            'No categories match "$searchQuery"',
            style: const TextStyle(color: Colors.white70, fontSize: 15),
            textAlign: TextAlign.center,
          ),
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount;

          if (constraints.maxWidth < 600) {
            crossAxisCount = 2;
          } else if (constraints.maxWidth < 900) {
            crossAxisCount = 3;
          } else if (constraints.maxWidth < 1200) {
            crossAxisCount = 4;
          } else {
            crossAxisCount = 5;
          }

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOut,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: GridView.builder(
              key: ValueKey("${searchQuery}_${filteredCategories.length}"),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: filteredCategories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: .78,
              ),
              itemBuilder: (context, index) {
                final category = filteredCategories[index];

                final bool isTrending = index % 3 == 0;

                return _animatedCategoryCard(
                  index: index,
                  category: category,
                  isTrending: isTrending,
                );
              },
            ),
          );
        },
      );
    });
  }

  // ============================================================
  // ANIMATED CATEGORY CARD
  // ============================================================

  Widget _animatedCategoryCard({
    required int index,
    required dynamic category,
    required bool isTrending,
  }) {
    final int delay = (index * 70).clamp(0, 700);

    return TweenAnimationBuilder<double>(
      key: ValueKey("category_${category.name}_$searchQuery"),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 500 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final curvedValue = Curves.easeOutCubic.transform(value);

        return Opacity(
          opacity: curvedValue,
          child: Transform.translate(
            offset: Offset(0, 35 * (1 - curvedValue)),
            child: Transform.scale(
              scale: 0.94 + (0.06 * curvedValue),
              child: child,
            ),
          ),
        );
      },
      child: _CategoryCardContent(
        category: category,
        isTrending: isTrending,
        primary: primary,
        onTap: () {
          Get.to(
                () => getCategoryScreen(category.name),
            transition: Transition.rightToLeft,
            duration: const Duration(milliseconds: 350),
          );
        },
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _animatedEmptyState(Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.85 + (0.15 * value), child: child),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Center(child: child),
      ),
    );
  }

  // ============================================================
  // PRESS / RIPPLE BUTTON
  // ============================================================

  Widget _animatedPressButton({
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: primary.withOpacity(.20),
        highlightColor: primary.withOpacity(.08),
        child: child,
      ),
    );
  }

  // ============================================================
  // POP ANIMATION
  // ============================================================

  Widget _popAnimation({required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: child,
    );
  }

  // ============================================================
  // CATEGORY SCREENS
  // ============================================================

  Widget getCategoryScreen(String name) {
    switch (name.toLowerCase()) {
      case "men clothing":
        return const ClothingScreen();

      case "women clothing":
        return const WomenClothingScreen();

      case "electronics":
        return const ElectronicsScreen();

      case "sports & entertainment":
        return const SportsEntertainmentScreen();

      case "beauty & personal care":
        return const BeautyScreen();

      case "web themes & templates":
        return const WebScreen();

      case "medicine & health care":
        return const MedHealthScreen();

      case "home & garden":
        return const HGardenScreen();

      case "vehicles & accessories":
        return const VehicleAccessoriesScreen();

      default:
        return AllProductsScreen();
    }
  }
}

// ================================================================
// CATEGORY CARD WIDGET
// ================================================================

class _CategoryCardContent extends StatefulWidget {
  final dynamic category;
  final bool isTrending;
  final Color primary;
  final VoidCallback onTap;

  const _CategoryCardContent({
    required this.category,
    required this.isTrending,
    required this.primary,
    required this.onTap,
  });

  @override
  State<_CategoryCardContent> createState() => _CategoryCardContentState();
}

class _CategoryCardContentState extends State<_CategoryCardContent> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: widget.primary.withOpacity(.15),
        highlightColor: widget.primary.withOpacity(.06),
        onHighlightChanged: (value) {
          setState(() {
            _pressed = value;
          });
        },
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.04),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(.06)),
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.06),
                      Colors.transparent,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) {
                        return Transform.scale(scale: value, child: child);
                      },
                      child: Container(
                        height: 75,
                        width: 75,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              widget.primary.withOpacity(.25),
                              widget.primary.withOpacity(.01),
                            ],
                          ),
                        ),
                        child: Icon(
                          categoryIconFor(widget.category.name),
                          color: widget.primary,
                          size: 34,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        widget.category.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          "Explore",
                          style: TextStyle(
                            color: Color(0xFF19D3C5),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Color(0xFF19D3C5),
                          size: 10,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (widget.isTrending)
                Positioned(
                  top: 10,
                  left: 10,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 550),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(scale: value, child: child);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "NEW",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}