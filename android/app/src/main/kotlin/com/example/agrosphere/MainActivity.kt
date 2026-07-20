package com.example.agrosphere

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.UUID

class MainActivity : FlutterActivity() {
    private val channelName = "agrosphere/bluetooth"
    private val streamName = "agrosphere/bluetooth_stream"
    private val serialUuid: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    private val enableRequestCode = 3201
    private val permissionRequestCode = 3202

    private var pendingResult: MethodChannel.Result? = null
    private var pendingMethod: String? = null
    private var eventSink: EventChannel.EventSink? = null
    private var bluetoothSocket: BluetoothSocket? = null
    private var readerThread: Thread? = null
    private var scanReceiver: BroadcastReceiver? = null
    private var scanResult: MethodChannel.Result? = null
    private val scanDevices = linkedMapOf<String, Map<String, String>>()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (pendingResult != null) {
                    result.error("busy", "Bluetooth request already running.", null)
                    return@setMethodCallHandler
                }

                when (call.method) {
                    "requestEnable" -> requestEnable(result)
                    "pairedDevices" -> returnPairedDevices(result)
                    "availableDevices" -> returnAvailableDevices(result)
                    "connectToDevice" -> connectToDevice(call.argument<String>("address"), result)
                    "disconnect" -> {
                        disconnectSerial()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, streamName)
            .setStreamHandler(
                object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                        eventSink = events
                    }

                    override fun onCancel(arguments: Any?) {
                        eventSink = null
                    }
                }
            )
    }

    private fun hasScanPermission(): Boolean {
        val permission = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            Manifest.permission.BLUETOOTH_SCAN
        } else {
            Manifest.permission.ACCESS_FINE_LOCATION
        }

        return ContextCompat.checkSelfPermission(this, permission) == PackageManager.PERMISSION_GRANTED
    }

    private fun scanPermissions(): Array<String> {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            arrayOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }
    }

    private fun hasAllPermissions(permissions: Array<String>): Boolean {
        return permissions.all {
            ContextCompat.checkSelfPermission(this, it) == PackageManager.PERMISSION_GRANTED
        }
    }

    @SuppressLint("MissingPermission")
    private fun connectToDevice(address: String?, result: MethodChannel.Result) {
        if (address.isNullOrBlank()) {
            result.success(false)
            return
        }

        val adapter = bluetoothAdapter()
        if (adapter == null || !adapter.isEnabled) {
            result.success(false)
            return
        }

        if (!hasConnectPermission()) {
            requestConnectPermission("connectToDevice:$address", result)
            return
        }

        disconnectSerial()

        readerThread = Thread {
            try {
                val device = adapter.getRemoteDevice(address)
                val socket = device.createRfcommSocketToServiceRecord(serialUuid)
                socket.connect()
                bluetoothSocket = socket
                postEvent("connected:${device.name ?: address}")
                postResult(result, true)
                readSerial(socket)
            } catch (error: IOException) {
                postEvent("error:${error.message ?: "Bluetooth connection failed"}")
                postResult(result, false)
                disconnectSerial()
            } catch (error: IllegalArgumentException) {
                postEvent("error:${error.message ?: "Invalid Bluetooth address"}")
                postResult(result, false)
                disconnectSerial()
            } catch (error: SecurityException) {
                postEvent("error:${error.message ?: "Bluetooth permission denied"}")
                postResult(result, false)
                disconnectSerial()
            }
        }
        readerThread?.start()
    }

    private fun readSerial(socket: BluetoothSocket) {
        try {
            val input = socket.inputStream
            val buffer = ByteArray(256)
            val pending = StringBuilder()
            while (!Thread.currentThread().isInterrupted && socket.isConnected) {
                val count = input.read(buffer)
                if (count <= 0) break

                val chunk = String(buffer, 0, count, Charsets.UTF_8)
                pending.append(chunk)

                var newlineIndex = pending.indexOf("\n")
                while (newlineIndex >= 0) {
                    val line = pending.substring(0, newlineIndex).trim()
                    pending.delete(0, newlineIndex + 1)
                    if (line.isNotEmpty()) postEvent(line)
                    newlineIndex = pending.indexOf("\n")
                }

                val text = pending.toString().trim()
                if (text.isNotEmpty() && text.length >= 3) {
                    postEvent(text)
                }
            }
        } catch (error: IOException) {
            postEvent("error:${error.message ?: "Bluetooth stream closed"}")
        } catch (error: SecurityException) {
            postEvent("error:${error.message ?: "Bluetooth permission denied"}")
        } finally {
            postEvent("disconnected")
            disconnectSerial()
        }
    }

    private fun postEvent(message: String) {
        mainHandler.post {
            eventSink?.success(message)
        }
    }

    private fun postResult(result: MethodChannel.Result, value: Boolean) {
        mainHandler.post {
            result.success(value)
        }
    }

    private fun disconnectSerial() {
        readerThread?.interrupt()
        readerThread = null
        try {
            bluetoothSocket?.close()
        } catch (_: IOException) {
        }
        bluetoothSocket = null
    }

    private fun bluetoothAdapter(): BluetoothAdapter? {
        val manager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        return manager.adapter
    }

    private fun hasConnectPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.BLUETOOTH_CONNECT
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestConnectPermission(method: String, result: MethodChannel.Result) {
        requestBluetoothPermissions(method, result, arrayOf(Manifest.permission.BLUETOOTH_CONNECT))
    }

    private fun requestBluetoothPermissions(
        method: String,
        result: MethodChannel.Result,
        permissions: Array<String>
    ) {
        pendingMethod = method
        pendingResult = result
        ActivityCompat.requestPermissions(
            this,
            permissions,
            permissionRequestCode
        )
    }

    @SuppressLint("MissingPermission")
    private fun requestEnable(result: MethodChannel.Result) {
        val adapter = bluetoothAdapter()
        if (adapter == null) {
            result.success(false)
            return
        }

        if (!hasConnectPermission()) {
            requestConnectPermission("requestEnable", result)
            return
        }

        if (adapter.isEnabled) {
            result.success(true)
            return
        }

        pendingMethod = "requestEnable"
        pendingResult = result
        startActivityForResult(
            Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE),
            enableRequestCode
        )
    }

    @SuppressLint("MissingPermission")
    private fun returnPairedDevices(result: MethodChannel.Result) {
        val adapter = bluetoothAdapter()
        if (adapter == null) {
            result.success(emptyList<Map<String, String>>())
            return
        }

        if (!hasConnectPermission()) {
            requestConnectPermission("pairedDevices", result)
            return
        }

        val devices = adapter.bondedDevices.map { device ->
            mapOf(
                "name" to (device.name ?: "Unknown device"),
                "address" to device.address
            )
        }
        result.success(devices)
    }

    @SuppressLint("MissingPermission")
    private fun returnAvailableDevices(result: MethodChannel.Result) {
        if (scanResult != null) {
            result.error("busy", "Bluetooth scan already running.", null)
            return
        }

        val adapter = bluetoothAdapter()
        if (adapter == null || !adapter.isEnabled) {
            result.success(emptyList<Map<String, String>>())
            return
        }

        val permissions = scanPermissions()
        if (!hasAllPermissions(permissions)) {
            requestBluetoothPermissions("availableDevices", result, permissions)
            return
        }

        scanResult = result
        scanDevices.clear()

        adapter.bondedDevices.forEach { device ->
            addScanDevice(device)
        }

        scanReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                when (intent?.action) {
                    BluetoothDevice.ACTION_FOUND -> {
                        val device = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            intent.getParcelableExtra(
                                BluetoothDevice.EXTRA_DEVICE,
                                BluetoothDevice::class.java
                            )
                        } else {
                            @Suppress("DEPRECATION")
                            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                        }
                        if (device != null) addScanDevice(device)
                    }
                    BluetoothAdapter.ACTION_DISCOVERY_FINISHED -> finishScan()
                }
            }
        }

        val filter = IntentFilter().apply {
            addAction(BluetoothDevice.ACTION_FOUND)
            addAction(BluetoothAdapter.ACTION_DISCOVERY_FINISHED)
        }
        registerReceiver(scanReceiver, filter)

        val started = adapter.startDiscovery()
        if (!started) {
            finishScan()
            return
        }

        mainHandler.postDelayed({ finishScan() }, 2000)
    }

    @SuppressLint("MissingPermission")
    private fun addScanDevice(device: BluetoothDevice) {
        val address = device.address ?: return
        scanDevices[address] = mapOf(
            "name" to (device.name ?: "Unknown device"),
            "address" to address
        )
    }

    @SuppressLint("MissingPermission")
    private fun finishScan() {
        val result = scanResult ?: return
        scanResult = null

        try {
            bluetoothAdapter()?.cancelDiscovery()
        } catch (_: SecurityException) {
        }

        scanReceiver?.let { receiver ->
            try {
                unregisterReceiver(receiver)
            } catch (_: IllegalArgumentException) {
            }
        }
        scanReceiver = null

        result.success(scanDevices.values.toList())
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == enableRequestCode && pendingMethod == "requestEnable") {
            val result = pendingResult
            pendingResult = null
            pendingMethod = null
            result?.success(bluetoothAdapter()?.isEnabled == true)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)

        if (requestCode != permissionRequestCode) return

        val method = pendingMethod
        val result = pendingResult
        pendingResult = null
        pendingMethod = null

        if (grantResults.isEmpty() || grantResults.any { it != PackageManager.PERMISSION_GRANTED }) {
            result?.success(
                if (method == "pairedDevices" || method == "availableDevices") {
                    emptyList<Map<String, String>>()
                } else {
                    false
                }
            )
            return
        }

        when (method) {
            "requestEnable" -> result?.let { requestEnable(it) }
            "pairedDevices" -> result?.let { returnPairedDevices(it) }
            "availableDevices" -> result?.let { returnAvailableDevices(it) }
            else -> {
                if (method?.startsWith("connectToDevice:") == true) {
                    result?.let { connectToDevice(method.substringAfter("connectToDevice:"), it) }
                }
            }
        }
    }

    override fun onDestroy() {
        finishScan()
        disconnectSerial()
        super.onDestroy()
    }
}
