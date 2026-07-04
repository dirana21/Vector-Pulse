package com.windespirestudio.vector_pulse

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.media.MediaPlayer
import android.media.SoundPool
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sin
import kotlin.random.Random

class MainActivity : FlutterActivity() {
    private lateinit var audio: GameAudio

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        audio = GameAudio(this)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "vector_pulse/audio"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "startMusic" -> {
                    audio.startMusic(
                        call.argument<Int>("theme") ?: 0,
                        call.argument<Int>("bpm") ?: 124
                    )
                    result.success(null)
                }
                "stopMusic" -> {
                    audio.stopMusic()
                    result.success(null)
                }
                "pauseMusic" -> {
                    audio.pauseMusic()
                    result.success(null)
                }
                "resumeMusic" -> {
                    audio.resumeMusic()
                    result.success(null)
                }
                "pauseGameplay" -> {
                    audio.pauseGameplay()
                    result.success(null)
                }
                "resumeGameplay" -> {
                    audio.resumeGameplay()
                    result.success(null)
                }
                "playSfx" -> {
                    audio.playSfx(
                        call.argument<String>("family") ?: "pulse",
                        call.argument<Int>("variant") ?: 0,
                        call.argument<Int>("durationMs")
                    )
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        if (::audio.isInitialized) audio.release()
        super.onDestroy()
    }
}

private class GameAudio(private val context: Context) {
    private val sampleRate = 44100
    private val random = Random(System.nanoTime().toInt())
    private val mainHandler = Handler(Looper.getMainLooper())
    private val activeFamilyStreams = mutableMapOf<String, Int>()
    private val activeFamilyPlayers = mutableMapOf<String, MediaPlayer>()
    private val pausedFamilyPlayers = mutableSetOf<String>()
    private val familyStopTokens = mutableMapOf<String, Int>()
    private val familyStopAtMs = mutableMapOf<String, Long>()
    private val familyStopRemainingMs = mutableMapOf<String, Long>()
    private val soundPool = SoundPool.Builder()
        .setMaxStreams(16)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
        )
        .build()

    private fun load(vararg resources: Int): IntArray =
        resources.map { soundPool.load(context, it, 1) }.toIntArray()

    private fun loadAssets(vararg assetPaths: String): IntArray =
        assetPaths.mapNotNull { assetPath ->
            try {
                val lookupKey = FlutterInjector.instance()
                    .flutterLoader()
                    .getLookupKeyForAsset(assetPath)
                context.assets.openFd(lookupKey).use { descriptor ->
                    soundPool.load(descriptor, 1)
                }
            } catch (_: Exception) {
                null
            }
        }.toIntArray()

    private fun preferAsset(assetSounds: IntArray, fallback: IntArray): IntArray =
        if (assetSounds.isNotEmpty()) assetSounds else fallback

    private fun releasePlayer(player: MediaPlayer) {
        try {
            if (player.isPlaying) player.stop()
        } catch (_: Exception) {
        }
        player.release()
    }

    private fun stopFamily(family: String) {
        familyStopTokens[family] = (familyStopTokens[family] ?: 0) + 1
        familyStopAtMs.remove(family)
        familyStopRemainingMs.remove(family)
        pausedFamilyPlayers.remove(family)
        activeFamilyStreams.remove(family)?.let { soundPool.stop(it) }
        activeFamilyPlayers.remove(family)?.let { releasePlayer(it) }
    }

    private fun scheduleLongStop(family: String, player: MediaPlayer, durationMs: Int?) {
        if (durationMs == null) return
        val token = (familyStopTokens[family] ?: 0) + 1
        familyStopTokens[family] = token
        familyStopAtMs[family] = SystemClock.uptimeMillis() + durationMs.toLong()
        familyStopRemainingMs.remove(family)
        postLongStopCheck(family, player, token)
    }

    private fun postLongStopCheck(family: String, player: MediaPlayer, token: Int) {
        val stopAt = familyStopAtMs[family] ?: return
        val delay = maxOf(16L, stopAt - SystemClock.uptimeMillis())
        mainHandler.postDelayed({
            if (familyStopTokens[family] == token &&
                activeFamilyPlayers[family] == player
            ) {
                if (gameplayPaused) {
                    postLongStopCheck(family, player, token)
                    return@postDelayed
                }
                val currentStopAt = familyStopAtMs[family] ?: return@postDelayed
                if (SystemClock.uptimeMillis() >= currentStopAt) {
                    activeFamilyPlayers.remove(family)
                    familyStopTokens.remove(family)
                    familyStopAtMs.remove(family)
                    familyStopRemainingMs.remove(family)
                    pausedFamilyPlayers.remove(family)
                    releasePlayer(player)
                } else {
                    postLongStopCheck(family, player, token)
                }
            }
        }, delay)
    }

    private fun playLongAsset(
        family: String,
        assetPath: String,
        volume: Float,
        durationMs: Int?
    ): Boolean {
        var player: MediaPlayer? = null
        return try {
            if (family == "gravity") {
                activeFamilyPlayers[family]?.let { existing ->
                    scheduleLongStop(family, existing, durationMs)
                    return true
                }
            }
            val lookupKey = FlutterInjector.instance()
                .flutterLoader()
                .getLookupKeyForAsset(assetPath)
            val mediaPlayer = MediaPlayer()
            player = mediaPlayer
            mediaPlayer.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            context.assets.openFd(lookupKey).use { descriptor ->
                mediaPlayer.setDataSource(
                    descriptor.fileDescriptor,
                    descriptor.startOffset,
                    descriptor.length
                )
            }
            mediaPlayer.setVolume(volume, volume)
            mediaPlayer.isLooping = family == "flame" && durationMs != null
            mediaPlayer.setOnCompletionListener { completed ->
                if (activeFamilyPlayers[family] == completed) {
                    activeFamilyPlayers.remove(family)
                }
                familyStopTokens.remove(family)
                familyStopAtMs.remove(family)
                familyStopRemainingMs.remove(family)
                pausedFamilyPlayers.remove(family)
                completed.release()
            }
            mediaPlayer.prepare()
            stopFamily(family)
            activeFamilyPlayers[family] = mediaPlayer
            mediaPlayer.start()
            scheduleLongStop(family, mediaPlayer, durationMs)
            true
        } catch (_: Exception) {
            player?.release()
            false
        }
    }

    private val pulse = load(
        R.raw.vp_wp_pulse_0,
        R.raw.vp_wp_pulse_1,
        R.raw.vp_wp_pulse_2,
        R.raw.vp_wp_pulse_3
    )
    private val orbital = load(
        R.raw.vp_wp_orbital_0,
        R.raw.vp_wp_orbital_1,
        R.raw.vp_wp_orbital_2
    )
    private val plasma = load(
        R.raw.vp_wp_plasma_0,
        R.raw.vp_wp_plasma_1,
        R.raw.vp_wp_plasma_2,
        R.raw.vp_wp_plasma_3
    )
    private val mine = load(
        R.raw.vp_wp_mine_0,
        R.raw.vp_wp_mine_1,
        R.raw.vp_wp_mine_2
    )
    private val beam = load(
        R.raw.vp_wp_laser_0,
        R.raw.vp_wp_laser_1,
        R.raw.vp_wp_laser_2,
        R.raw.vp_wp_laser_3
    )
    private val shrapnel = load(
        R.raw.vp_wp_shrapnel_0,
        R.raw.vp_wp_shrapnel_1,
        R.raw.vp_wp_shrapnel_2,
        R.raw.vp_wp_shrapnel_3
    )
    private val aura = load(
        R.raw.vp_wp_aura_0,
        R.raw.vp_wp_aura_1,
        R.raw.vp_wp_aura_2
    )
    private val lightning = load(
        R.raw.vp_wp_lightning_0,
        R.raw.vp_wp_lightning_1,
        R.raw.vp_wp_lightning_2,
        R.raw.vp_wp_lightning_3
    )
    private val boomerang = load(
        R.raw.vp_wp_boomerang_0,
        R.raw.vp_wp_boomerang_1,
        R.raw.vp_wp_boomerang_2,
        R.raw.vp_wp_boomerang_3
    )
    private val gravity = load(
        R.raw.vp_wp_gravity_0,
        R.raw.vp_wp_gravity_1,
        R.raw.vp_wp_gravity_2,
        R.raw.vp_wp_gravity_3
    )
    private val flame = load(
        R.raw.vp_wp_flame_0,
        R.raw.vp_wp_flame_1,
        R.raw.vp_wp_flame_2,
        R.raw.vp_wp_flame_3
    )
    private val meteor = load(
        R.raw.vp_wp_meteor_0,
        R.raw.vp_wp_meteor_1,
        R.raw.vp_wp_meteor_2,
        R.raw.vp_wp_meteor_3
    )
    private val railgun = load(
        R.raw.vp_wp_railgun_0,
        R.raw.vp_wp_railgun_1,
        R.raw.vp_wp_railgun_2,
        R.raw.vp_wp_railgun_3
    )
    private val disc = load(
        R.raw.vp_wp_disc_0,
        R.raw.vp_wp_disc_1,
        R.raw.vp_wp_disc_2,
        R.raw.vp_wp_disc_3
    )
    private val spike = load(
        R.raw.vp_wp_spike_0,
        R.raw.vp_wp_spike_1,
        R.raw.vp_wp_spike_2,
        R.raw.vp_wp_spike_3
    )
    private val blade = load(
        R.raw.vp_wp_blade_0,
        R.raw.vp_wp_blade_1,
        R.raw.vp_wp_blade_2,
        R.raw.vp_wp_blade_3
    )
    private val drone = load(
        R.raw.vp_wp_drone_0,
        R.raw.vp_wp_drone_1,
        R.raw.vp_wp_drone_2,
        R.raw.vp_wp_drone_3
    )
    private val vector = load(
        R.raw.vp_wp_vector_0,
        R.raw.vp_wp_vector_1,
        R.raw.vp_wp_vector_2,
        R.raw.vp_wp_vector_3
    )
    private val userPulse = loadAssets("assets/sounds/pulse_shot.mp3")
    private val userOrbital = loadAssets("assets/sounds/orbital_saw.mp3")
    private val userPlasma = loadAssets("assets/sounds/plasma_shot.mp3")
    private val userMine = loadAssets("assets/sounds/mine_place.mp3")
    private val userMineExplode = loadAssets("assets/sounds/mine_explode.mp3")
    private val userLaser = loadAssets("assets/sounds/laser_fire.mp3")
    private val userShrapnel = loadAssets("assets/sounds/shrapnel_shot.mp3")
    private val userAura = loadAssets("assets/sounds/aura_pulse.mp3")
    private val userLightning = loadAssets("assets/sounds/lightning_zap.mp3")
    private val userBoomerang = loadAssets("assets/sounds/boomerang_throw.mp3")
    private val userGravity = intArrayOf()
    private val userFlame = intArrayOf()
    private val userMeteor = loadAssets("assets/sounds/meteor_fall.mp3")
    private val userMeteorImpact = loadAssets("assets/sounds/meteor_impact.mp3")
    private val userRailgun = loadAssets("assets/sounds/railgun_fire.mp3")
    private val userDisc = loadAssets("assets/sounds/bounce_disc_throw.mp3")
    private val userSpike = loadAssets("assets/sounds/spike_spawn.mp3")
    private val userBlade = loadAssets("assets/sounds/blade_sweep.mp3")
    private val userDrone = loadAssets("assets/sounds/drone_shot.mp3")
    private val userVector = loadAssets("assets/sounds/vector_cannon_shot.mp3")
    private val userBossAlarm = loadAssets("assets/sounds/Boss_Alarm.mp3")
    private val longAssetFamilies = mapOf(
        "gravity" to "assets/sounds/black_hole_cast.mp3",
        "flame" to "assets/sounds/flamethrower_loop.mp3"
    )
    private val skill = load(
        R.raw.vp_ui_skill_0,
        R.raw.vp_ui_skill_1,
        R.raw.vp_ui_skill_2,
        R.raw.vp_ui_skill_3
    )
    private val enemyProjectile = load(
        R.raw.vp_enemy_projectile_0,
        R.raw.vp_enemy_projectile_1,
        R.raw.vp_enemy_projectile_2
    )
    private val hitFlesh = load(
        R.raw.vp_hit_flesh_0,
        R.raw.vp_hit_flesh_1,
        R.raw.vp_hit_flesh_2,
        R.raw.vp_hit_flesh_3
    )
    private val hitHeavy = load(
        R.raw.vp_hit_heavy_0,
        R.raw.vp_hit_heavy_1,
        R.raw.vp_hit_heavy_2,
        R.raw.vp_hit_heavy_3
    )
    private val hitArmor = load(
        R.raw.vp_hit_armor_0,
        R.raw.vp_hit_armor_1,
        R.raw.vp_hit_armor_2,
        R.raw.vp_hit_armor_3
    )
    private val breakFlesh = load(
        R.raw.vp_break_flesh_0,
        R.raw.vp_break_flesh_1,
        R.raw.vp_break_flesh_2,
        R.raw.vp_break_flesh_3
    )
    private val breakArmor = load(
        R.raw.vp_break_armor_0,
        R.raw.vp_break_armor_1,
        R.raw.vp_break_armor_2,
        R.raw.vp_break_armor_3
    )
    private val slamEnemy = load(
        R.raw.vp_slam_enemy_0,
        R.raw.vp_slam_enemy_1,
        R.raw.vp_slam_enemy_2
    )
    private val slamArmor = load(
        R.raw.vp_slam_armor_0,
        R.raw.vp_slam_armor_1,
        R.raw.vp_slam_armor_2
    )
    private val bossHit = load(
        R.raw.vp_boss_hit_0,
        R.raw.vp_boss_hit_1,
        R.raw.vp_boss_hit_2,
        R.raw.vp_boss_hit_3
    )
    private val bossHitHeavy = load(
        R.raw.vp_boss_hit_heavy_0,
        R.raw.vp_boss_hit_heavy_1,
        R.raw.vp_boss_hit_heavy_2,
        R.raw.vp_boss_hit_heavy_3
    )
    private val bossShot = load(
        R.raw.vp_boss_shot_0,
        R.raw.vp_boss_shot_1,
        R.raw.vp_boss_shot_2,
        R.raw.vp_boss_shot_3,
        R.raw.vp_boss_shot_4
    )
    private val bossSlam = load(
        R.raw.vp_boss_slam_0,
        R.raw.vp_boss_slam_1,
        R.raw.vp_boss_slam_2,
        R.raw.vp_boss_slam_3
    )
    private val bossImpact = load(
        R.raw.vp_boss_impact_0,
        R.raw.vp_boss_impact_1,
        R.raw.vp_boss_impact_2,
        R.raw.vp_boss_impact_3
    )
    private val bossVoice = load(
        R.raw.vp_boss_voice_0,
        R.raw.vp_boss_voice_1,
        R.raw.vp_boss_voice_2
    )
    private val bossTransform = load(
        R.raw.vp_boss_transform_0,
        R.raw.vp_boss_transform_1,
        R.raw.vp_boss_transform_2,
        R.raw.vp_boss_transform_3
    )
    private val bossShift = load(
        R.raw.vp_boss_shift_0,
        R.raw.vp_boss_shift_1,
        R.raw.vp_boss_shift_2
    )
    private val bossDeath = load(
        R.raw.vp_boss_death_0,
        R.raw.vp_boss_death_1,
        R.raw.vp_boss_death_2,
        R.raw.vp_boss_death_3
    )

    private val soundFamilies: Map<String, IntArray> = mapOf(
        "pulse" to preferAsset(userPulse, pulse),
        "orbital" to preferAsset(userOrbital, orbital),
        "plasma" to preferAsset(userPlasma, plasma),
        "mine" to preferAsset(userMine, mine),
        "mine_explode" to preferAsset(userMineExplode, mine),
        "laser" to preferAsset(userLaser, beam),
        "shrapnel" to preferAsset(userShrapnel, shrapnel),
        "aura" to preferAsset(userAura, aura),
        "lightning" to preferAsset(userLightning, lightning),
        "boomerang" to preferAsset(userBoomerang, boomerang),
        "disc" to preferAsset(userDisc, disc),
        "gravity" to preferAsset(userGravity, gravity),
        "flame" to preferAsset(userFlame, flame),
        "meteor" to preferAsset(userMeteor, meteor),
        "meteor_impact" to preferAsset(userMeteorImpact, meteor),
        "railgun" to preferAsset(userRailgun, railgun),
        "spike" to preferAsset(userSpike, spike),
        "blade" to preferAsset(userBlade, blade),
        "drone" to preferAsset(userDrone, drone),
        "vector" to preferAsset(userVector, vector),
        "skill" to skill,
        "level_up" to skill,
        "evolution_ready" to skill,
        "evolution" to skill,
        "enemy_shot" to enemyProjectile,
        "enemy_hit" to hitFlesh,
        "enemy_hit_heavy" to hitHeavy,
        "armor_hit" to hitArmor,
        "enemy_break" to breakFlesh,
        "armor_break" to breakArmor,
        "enemy_slam" to slamEnemy,
        "armor_slam" to slamArmor,
        "boss_hit" to bossHit,
        "boss_hit_heavy" to bossHitHeavy,
        "boss_shot" to bossShot,
        "boss_slam" to bossSlam,
        "boss_impact" to bossImpact,
        "boss_voice" to bossVoice,
        "boss_alarm" to preferAsset(userBossAlarm, bossVoice),
        "boss_transform" to bossTransform,
        "boss_shift" to bossShift,
        "boss_death" to bossDeath,
        "boss" to bossSlam
    )

    private val singleVoiceFamilies = setOf(
        "orbital",
        "aura",
        "boomerang",
        "disc",
        "gravity",
        "flame",
        "meteor",
        "railgun",
        "blade",
        "boss_alarm"
    )

    private val pauseAllowedFamilies = setOf(
        "level_up",
        "evolution_ready",
        "evolution",
        "chest_open",
        "boss_death"
    )

    private val maxSfxDurationMs: Map<String, Int> = mapOf(
        "pulse" to 520,
        "orbital" to 620,
        "plasma" to 620,
        "mine" to 520,
        "mine_explode" to 920,
        "laser" to 620,
        "shrapnel" to 560,
        "aura" to 540,
        "lightning" to 720,
        "boomerang" to 1550,
        "disc" to 920,
        "flame" to 920,
        "meteor" to 1020,
        "meteor_impact" to 780,
        "railgun" to 1450,
        "spike" to 540,
        "blade" to 380,
        "drone" to 260,
        "vector" to 680,
        "boss_alarm" to 7440
    )

    @Volatile private var musicRunning = false
    @Volatile private var musicPaused = false
    @Volatile private var gameplayPaused = false
    @Volatile private var musicGeneration = 0
    private var musicThread: Thread? = null

    fun playSfx(family: String, variant: Int, durationMs: Int? = null) {
        if (gameplayPaused && family !in pauseAllowedFamilies) return
        val sounds = soundFamilies[family] ?: pulse
        val volume = when (family) {
            "flame" -> 0.23f
            "aura" -> 0.15f
            "drone" -> 0.24f
            "mine_explode" -> 0.42f
            "meteor_impact" -> 0.46f
            "enemy_hit" -> 0.18f
            "enemy_break", "enemy_hit_heavy" -> 0.25f
            "armor_hit", "armor_break" -> 0.31f
            "plasma", "laser", "lightning", "vector" -> 0.36f
            "shrapnel", "meteor" -> 0.36f
            "railgun" -> 0.52f
            "boss_hit", "boss_hit_heavy", "boss_shot",
            "boss_slam", "boss_impact", "boss_death" -> 0.45f
            "boss_alarm" -> 0.58f
            "boss_voice", "boss_transform" -> 0.38f
            "level_up" -> 0.30f
            "evolution_ready", "evolution" -> 0.42f
            else -> 0.30f
        }
        val rate = when (family) {
            "boomerang" -> 1.45f
            "railgun" -> 1.22f
            "aura" -> 1.35f
            "laser" -> 1.18f
            "disc" -> 1.12f
            "gravity" -> 1.0f
            "pulse", "plasma", "shrapnel", "vector" -> 1.08f
            "flame", "mine_explode", "meteor_impact", "boss_alarm",
            "boss_voice", "boss_transform", "boss_death" -> 1.0f
            "armor_hit", "armor_break", "meteor",
            "boss_slam", "boss_impact" -> 0.94f + random.nextFloat() * 0.04f
            else -> 0.97f + random.nextFloat() * 0.07f
        }
        val durationOverrideMs = durationMs?.takeIf { it > 0 }
        longAssetFamilies[family]?.let { assetPath ->
            if (playLongAsset(family, assetPath, volume, durationOverrideMs)) return
        }
        if (sounds.isEmpty()) return
        val index = Math.floorMod(variant + random.nextInt(sounds.size), sounds.size)
        if (family in singleVoiceFamilies) {
            stopFamily(family)
        }
        val streamId = soundPool.play(
            sounds[index],
            volume,
            volume,
            if (family.startsWith("boss_")) 2 else 1,
            0,
            rate
        )
        if (streamId != 0) {
            if (family in singleVoiceFamilies) activeFamilyStreams[family] = streamId
            val stopAfterMs = durationOverrideMs ?: maxSfxDurationMs[family]
            stopAfterMs?.let { durationMs ->
                mainHandler.postDelayed({
                    if (activeFamilyStreams[family] == streamId) {
                        activeFamilyStreams.remove(family)
                    }
                    soundPool.stop(streamId)
                }, durationMs.toLong())
            }
        }
    }

    fun startMusic(theme: Int, bpm: Int) {
        stopMusic()
        musicRunning = true
        musicPaused = false
        val generation = ++musicGeneration
        musicThread = thread(name = "VectorPulseMusic", isDaemon = true) {
            val minBuffer = AudioTrack.getMinBufferSize(
                sampleRate,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            )
            val track = AudioTrack(
                AudioManager.STREAM_MUSIC,
                sampleRate,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                maxOf(minBuffer, 4096),
                AudioTrack.MODE_STREAM
            )
            track.setVolume(0.18f)
            track.play()
            val block = ShortArray(1024)
            var sampleCursor = 0L
            val musicRandom = Random(System.nanoTime().toInt())
            val beatSeconds = 60.0 / bpm
            val bassNotes = when (theme) {
                1 -> doubleArrayOf(55.0, 65.41, 73.42, 49.0)
                2 -> doubleArrayOf(46.25, 61.74, 69.30, 41.20)
                else -> doubleArrayOf(55.0, 73.42, 65.41, 82.41)
            }
            while (musicRunning && generation == musicGeneration) {
                if (musicPaused) {
                    block.fill(0)
                    track.write(block, 0, block.size)
                    continue
                }
                for (i in block.indices) {
                    val t = sampleCursor.toDouble() / sampleRate
                    val beat = t / beatSeconds
                    val beatFraction = beat - beat.toInt()
                    val step = beat.toInt()
                    val kick =
                        sin(2 * PI * (52 + 70 * exp(-beatFraction * 18)) * t) *
                            exp(-beatFraction * 16)
                    val bassFrequency = bassNotes[(step / 2) % bassNotes.size]
                    val bass =
                        sin(2 * PI * bassFrequency * t) *
                            (0.50 + 0.25 * sin(2 * PI * beatFraction))
                    val arpeggio =
                        sin(2 * PI * bassFrequency * (4 + (step % 3)) * t) * 0.16
                    val offBeat = (beat + 0.5) - (beat + 0.5).toInt()
                    val hat = if (offBeat < 0.10) {
                        (musicRandom.nextDouble() * 2 - 1) *
                            exp(-offBeat * 42) * 0.18
                    } else {
                        0.0
                    }
                    val themeLayer = when (theme) {
                        1 -> sin(2 * PI * 31.0 * t) * 0.20
                        2 -> sin(2 * PI * 138.6 * t + sin(t * 0.7)) * 0.15
                        else -> sin(2 * PI * 110.0 * t) * 0.10
                    }
                    val mixed =
                        kick * 0.72 + bass * 0.44 + arpeggio + hat + themeLayer
                    block[i] = (mixed * 9000).toInt()
                        .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
                        .toShort()
                    sampleCursor++
                }
                track.write(block, 0, block.size)
            }
            track.stop()
            track.release()
        }
    }

    fun pauseMusic() {
        musicPaused = true
    }

    fun resumeMusic() {
        musicPaused = false
    }

    fun pauseGameplay() {
        if (gameplayPaused) return
        val now = SystemClock.uptimeMillis()
        familyStopAtMs.forEach { (family, stopAt) ->
            familyStopRemainingMs[family] = maxOf(0L, stopAt - now)
        }
        familyStopAtMs.clear()
        gameplayPaused = true
        try {
            soundPool.autoPause()
        } catch (_: Exception) {
        }
        activeFamilyPlayers.forEach { (family, player) ->
            try {
                if (player.isPlaying) {
                    player.pause()
                    pausedFamilyPlayers.add(family)
                }
            } catch (_: Exception) {
            }
        }
    }

    fun resumeGameplay() {
        if (!gameplayPaused) return
        gameplayPaused = false
        val now = SystemClock.uptimeMillis()
        familyStopRemainingMs.forEach { (family, remainingMs) ->
            val player = activeFamilyPlayers[family] ?: return@forEach
            val token = familyStopTokens[family] ?: return@forEach
            familyStopAtMs[family] = now + remainingMs
            postLongStopCheck(family, player, token)
        }
        familyStopRemainingMs.clear()
        try {
            soundPool.autoResume()
        } catch (_: Exception) {
        }
        val pausedFamilies = pausedFamilyPlayers.toList()
        pausedFamilyPlayers.clear()
        pausedFamilies.forEach { family ->
            activeFamilyPlayers[family]?.let { player ->
                try {
                    player.start()
                } catch (_: Exception) {
                }
            }
        }
    }

    fun stopMusic() {
        musicRunning = false
        musicGeneration++
        musicThread?.interrupt()
        musicThread = null
        stopSfx()
    }

    private fun stopSfx() {
        mainHandler.removeCallbacksAndMessages(null)
        activeFamilyStreams.values.forEach { streamId ->
            try {
                soundPool.stop(streamId)
            } catch (_: Exception) {
            }
        }
        activeFamilyPlayers.values.forEach { releasePlayer(it) }
        activeFamilyPlayers.clear()
        pausedFamilyPlayers.clear()
        familyStopTokens.clear()
        familyStopAtMs.clear()
        familyStopRemainingMs.clear()
        activeFamilyStreams.clear()
        gameplayPaused = false
        try {
            soundPool.autoResume()
        } catch (_: Exception) {
        }
    }

    fun release() {
        stopMusic()
        soundPool.release()
    }
}
