(
~audioPath = "C:/Users/psych/CreatureAudio/hhdrytakes.wav";

s.waitForBoot({

    if(File.exists(~audioPath).not) {
        ("Δεν υπάρχει wav: " ++ ~audioPath).warn;
        ^nil;
    };

    SynthDef(\finalAssignmentCreature, { |out=0, bufnum=0, amp=0.2, rate=1, pan=0|
        var sig;
        sig = PlayBuf.ar(2, bufnum, BufRateScale.kr(bufnum) * rate, loop: 1);
        sig = Balance2.ar(sig[0], sig[1], pan);
        sig = sig * amp;
        sig = FreeVerb.ar(sig, 0.25, 0.7, 0.3);
        Out.ar(out, sig);
    }).add;

    s.sync;

    if(~buf.notNil) { ~buf.free };
    if(~synth.notNil) { ~synth.free };
    if(~evolver.notNil) { ~evolver.stop };

    ~buf = Buffer.read(s, ~audioPath, action: { |b|

        ~synth = Synth(\finalAssignmentCreature, [
            \bufnum, b.bufnum,
            \amp, 0.2,
            \rate, 1,
            \pan, 0
        ]);

        // Ξεκινά evolver ΜΟΝΟ αφού υπάρχει synth
        ~evolver = Routine({
            loop {
                ~synth.set(
                    \rate, rrand(0.2, 2.2),
                    \pan, rrand(-1, 1),
                    \amp, rrand(0.15, 0.5)
                );
                rrand(1.5, 4).wait;
            }
        }).play;

        "Creature + Evolver started.".postln;
    });
});
)

(
if(~evolver.notNil) { ~evolver.stop };
if(~synth.notNil) { ~synth.free };
if(~buf.notNil) { ~buf.free };
)

