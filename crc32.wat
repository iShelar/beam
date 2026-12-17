;; CRC-32 (IEEE 802.3, the same checksum used by zip/png) in WebAssembly.
;; Memory layout: bytes 0..1023 = 256-entry u32 lookup table, data buffer starts at 1024.
(module
  (memory (export "memory") 2)

  ;; Build the lookup table. Call once after instantiation.
  (func (export "init")
    (local $n i32) (local $c i32) (local $k i32)
    (local.set $n (i32.const 0))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_u (local.get $n) (i32.const 256)))
        (local.set $c (local.get $n))
        (local.set $k (i32.const 0))
        (block $kd
          (loop $inner
            (br_if $kd (i32.ge_u (local.get $k) (i32.const 8)))
            (if (i32.and (local.get $c) (i32.const 1))
              (then (local.set $c (i32.xor (i32.const 0xEDB88320)
                                           (i32.shr_u (local.get $c) (i32.const 1)))))
              (else (local.set $c (i32.shr_u (local.get $c) (i32.const 1)))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $inner)))
        (i32.store (i32.shl (local.get $n) (i32.const 2)) (local.get $c))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $outer))))

  ;; Continue a running CRC over memory[ptr .. ptr+len).
  ;; Start with crc = 0; the returned value is the finished CRC of everything so far.
  (func (export "update") (param $crc i32) (param $ptr i32) (param $len i32) (result i32)
    (local $c i32) (local $end i32)
    (local.set $c (i32.xor (local.get $crc) (i32.const -1)))
    (local.set $end (i32.add (local.get $ptr) (local.get $len)))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $ptr) (local.get $end)))
        (local.set $c
          (i32.xor
            (i32.load
              (i32.shl
                (i32.and (i32.xor (local.get $c) (i32.load8_u (local.get $ptr))) (i32.const 0xFF))
                (i32.const 2)))
            (i32.shr_u (local.get $c) (i32.const 8))))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (br $l)))
    (i32.xor (local.get $c) (i32.const -1)))
)
