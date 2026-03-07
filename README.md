[Tutorial 3](#tutorial-3)  
[Tutorial 5](#tutorial-5)

# Tutorial 3

## Implementasi _Double Jump_  
Implementasi _double jump_ yang dibuat agar pemain bisa melakukan loncat sebanyak dua kali. Untuk implementasi nya, atribut dengan tipe data _boolean_ dibuat untuk membatasi banyak loncatan yang bisa dilakukan pemain. Atribut ini bernilai `false` ketika objek pemain diinisiasi dan tidak akan berubah selama pemain berada di lantai.
```py
var double_jump_enabled
func _ready() -> void:
	double_jump_enabled = false

func _physics_process(delta: float) -> void:
    if is_on_floor():
        double_jump_enabled=false
```
Ketika pemain melakukan loncatan sekali, atribut akan berubah nilainya menjadi `true`. Atribut kemudian bisa digunakan untuk mengaktifkan kemampuan pemain untuk melakukan loncatan saat masih ada di udara.
```py
    if is_on_floor() and Input.is_action_just_pressed("ui_up"):
            double_jump_enabled = true
            velocity.y = jump_speed
    elif double_jump_enabled == true and Input.is_action_just_pressed("ui_up"):
        velocity.y = jump_speed
        double_jump_enabled = false
```
## Implementasi _Dashing_
Implementasi _dashing_ dibuat agar pemain bisa berpindah ke suatu posisi dengan cepat. Terdapat 2 atribut untuk mengecek apakah pemain bisa melakukan _dash_ ke kiri dan ke kanan.  
```py
var dash_enabled_right
var dash_enabled_left

func _ready() -> void:
	dash_enabled_right = false
	dash_enabled_left = false
```
Ketika pemain menekan tombol untuk ke kiri atau ke kanan, _timer_ akan berjalan sebagai batas waktu pemain untuk mengaktifkan _dash_. Atribut _dash_ menjadi `true` selama _timer_ kemudian menjadi `false` lagi ketika waktu _timer_ habis.
```py
func _physics_process(delta: float) -> void:
    if Input.is_action_just_pressed("ui_right") and dash_enabled_right == false:
		timer.start(0.2)
		dash_enabled_right = true
	elif Input.is_action_just_pressed("ui_right") and dash_enabled_right:
		velocity.x = walk_speed * 25	
	if Input.is_action_just_pressed("ui_left") and dash_enabled_left == false:
		timer.start(0.2)
		dash_enabled_left = true
	elif Input.is_action_just_pressed("ui_left") and dash_enabled_left:
		velocity.x = -walk_speed * 25

func _on_timer_timeout() -> void:
	dash_enabled_right = false
	dash_enabled_left = false
```

## Implementasi _Crouching_
Untuk implementai _crouching_, saat pemain menahan tombol bawah, _walk speed_ akan berkurang menjadi 100. _Walk speed_ menjadi normal ketika pemain melepas tombol bawah.
```py
func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("ui_down") and is_on_floor():
		animation_player.play("crouch")
		walk_speed = 100
		is_crouching = true
	if Input.is_action_just_released("ui_down"):
        walk_speed = 200
		is_crouching = false
```

## Implementasi tampilan _sprite_ sesuai arah gerak karakter
Untuk menentukan arah karakter, atribut `is_facing_right` dibuat dengan nilai awal `true` sebagai tanda bahwa pemain sedang menghadap ke kanan karena secara _default_, _sprite_ karakter akan menghadap ke kanan. 
```py
var is_facing_right
func _ready() -> void:
	is_facing_right = true
```
Jika pemain sedang menghadap ke kanan tetapi arah jalannya mengarah ke kiri maka _sprite_ akan dibalik. Ini juga berlaku ketika pemain menghadap ke kiri tetapi arah jalannya ke kanan.
```py
func _physics_process(delta: float) -> void:
    if is_facing_right and velocity.x < 0:
		sprite_2d.scale.x *= -1
		is_facing_right = false
	elif is_facing_right == false and velocity.x > 0:
		sprite_2d.scale.x *= -1
		is_facing_right = true
```

## Implementasi animasi
Animasi diimplementasikan dengan menggunakan node `AnimationPlayer`. Kemudian node ini direfensikan pada _script_ pemain agar animasi yang dibuat bisa dimainkan. Beberapa animasi yang diimplementasikan sebagai berikut.  
- Animasi `idle`  
Animasi ini dimainkan saat pemain sedang berada di lantai dan tidak bergerak.
```py
if is_on_floor():
    if velocity.x == 0:
        animation_player.play("idle")
```
- Animasi `walk`  
Animasi ini dimainkan saat pemain sedang tidak loncat, tidak menunduk, dan sedang bergerak.
```py
if is_crouching == false and velocity.x != 0 and is_jumping==false:
	animation_player.play("walk")
```
- Animasi `jump`   
Animasi ini dimainkan saat pemain sedang tidak menyentuh lantai.
```py
if !is_on_floor():
	animation_player.play("jump")
```
- Animasi `crouch`  
Animasi ini dimainkan saat pemani sedang menahan tombol bawah.
```py
if Input.is_action_pressed("ui_down") and is_on_floor():
	animation_player.play("crouch")
```

# Tutorial 5

## Background Music
Terdapat 2 BGM pada level ini, BGM pertama akan dimainkan di bagian awal level dan BGM kedua dimainkan di bagian akhir level. Terdapat modifikasi properti `Attenuation` dari BGM. Jadi, saat pemain berjalan menjauhi area awal maka BGM pertama akan semakin samar dan akhirnya tidak terdengar. Lalu, BGM kedua akan terdengar saat pemain mendekati area akhir.  

## Objek baru dan SFX
Terdapat 2 objek baru di level yaitu kunci dan gembok. Kunci memiliki node `Area2D` yang akan mengirim signal ketika disentuh pemain. Ketika pemain menyentuh kunci, objek kunci akan dihapus, SFX kunci terbuka akan terdengar, dan gembok berubah menjadi animasi sprite bendera sebagai objektif. Kemudian, pemain bisa menyentuh bendera dan mendengar SFX kemenangan.    

Script objek `Key`
```py
extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.name=="Player":
		get_parent().queue_free()
```


Script objek `Objective`
```py
extends Node2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var win_audio: AudioStreamPlayer2D
@export var audio_unlock: AudioStreamPlayer2D
@export var collision_shape_2d: CollisionShape2D

var unlocked = false

func _on_Key_Trigger(body):
	if body.name == "Player":
		audio_unlock.play()
		animated_sprite_2d.play("flag")
		unlocked = true
		collision_shape_2d.queue_free()

func _on_Flag_Trigger(body):
	if body.name == "Player" and unlocked:
		win_audio.play()
```
