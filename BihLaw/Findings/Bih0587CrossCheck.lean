import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0587, cross-check (MH-672)

Second, independent formalization of BIH-0587 (`docs/method/cross-check.md`), written from the claim in MH-672
and the articles of the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22; the text with the
amendment 21/22 applied, `corpus/state/pravilnik-o-medicinskim-sredstvima/articles.jsonl`), before the first module
was opened.

**Claim.** Rule 5 (čl. 13) puts an invasive device used in the oral cavity up to the pharynx in Klasa I (tač. a 2)
and in Klasa IIa (tač. b 2), with no duration or other condition to tell the two apart.

## The text

čl. 13 (PRAVILO 5): "Sva invazivna medicinska sredstva koja se koriste u prirodnim tjelesnim otvorima i na otvorima
nastalim kirurškom intervencijom na tjelesnoj površini, osim kirurških invazivnih medicinskih sredstava koja nisu
namijenjena za povezivanje s aktivnim medicinskim sredstvom, razvrstavaju se u:
a) Klasu I: 1) ako su namijenjena prolaznoj uporabi, kao što su: zubarska ogledalca, materijali za izradu otisaka u
stomatologiji, rukavice za pregled bolesnika i slično; 2) ako se koriste u usnoj šupljini do ždrijela, u ušnom
kanalu do bubnjića, ili u nosnim otvorima.
b) Klasu IIa: 1) ako su namijenjeni kratkotrajnoj uporabi, …; 2) ako se upotrebljavaju u usnoj šupljini do
ždrijela, u uhu do bubnjića ili u nosnoj šupljini, kao što su: ortodontski žica, fiksne protetički zubne proteze i
nadomjesci, sredstva za plombe; 3) invazivna medicinska sredstva koja se koriste u tjelesnim otvorima, osim …
c) Klasa IIb: Ako su namijenjeni za dugotrajnu upotrebu, …"

Definitions and scope articles read: čl. 2 st. 1 tač. a ("invazivna medicinska sredstva su ona sredstva koja prodiru
u tijelo kroz kožu, prirodne ili vještačke otvore"), tač. b ("tjelesni otvor je svaki prirodni otvor na tijelu, kao i
vanjske površine očne jabučice, ili svaki trajni vještački otvor"), tač. c ("hirurško invazivno medicinsko sredstvo
je medicinsko sredstvo koje prodire u unutrašnjost tijela kroz tjelesnu površinu uz pomoć kirurškog zahvata");
čl. 4 st. 1 (the four classes), st. 3 (durations); čl. 7; čl. 8 (as replaced by 21/22).

čl. 8 st. 7: "U slučaju da za isto medicinsko sredstva vrijedi više pravila s obzirom na namjenu i način djelovanja
koje navodi proizvođač primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu klasu
medicinskih sredstava." čl. 8 st. 8: "Proizvođač uzima u obzir sva pravila razvrstavanja i provođenja radi
uspostavljanja pravilnog razvrstavanja za sredstvo". čl. 8 st. 1: "Primjena pravila za razvrstavanje medicinskih
sredstava ovisi o namjeni medicinskog sredstva." čl. 8 st. 4 (a device not meant for one part of the body: the use
of highest risk) does not reach a device used only in the mouth.

## Choices

* The conduct is the class the manufacturer gives the device (čl. 8 st. 8); each item of čl. 13 is a duty to put
  the devices it names in its class.
* The items under a class are alternatives: each begins with its own "ako" and b) 3) cannot be read as cumulative
  with b) 1). So tač. a 2 and tač. b 2 each classify on the place of use alone, whatever the duration.
* The lead-in ("Sva invazivna … osim kirurških invazivnih … koja nisu namijenjena za povezivanje s aktivnim
  medicinskim sredstvom") is a condition of both items alike (`ruleFive`); its "i" joins two kinds of openings
  (natural orifices and openings made surgically), it does not ask for both.
* Places. "u usnoj šupljini do ždrijela" is word for word in both items. "u ušnom kanalu do bubnjića" and "u uhu do
  bubnjića" are one place for an invasive device used in a body orifice (inside the ear up to the eardrum is the ear
  canal), so one `Site.earToDrum`. The nose is a reading (`Nasal`): `distinct` takes "nosni otvori" (the openings)
  and "nosna šupljina" (the cavity behind them) as two places; `nostrilsInCavity` takes a device in the nostrils as
  in the nasal cavity too, which makes tač. a 2 strictly narrower than tač. b 2.
* čl. 8 st. 7 is a reading (`St7`): `reaches` takes tač. a 2 and tač. b 2 as "više pravila" that hold for the same
  device on account of the place of use the manufacturer states, so the rule with the higher class (b 2) applies:
  tač. a 2 `yields` to tač. b 2 (express). `numberedRulesOnly` takes "pravila" as the numbered rules (the heading of
  čl. 13 is "PRAVILO 5", one rule), so st. 7 orders Rule 5 against another rule and not two items of Rule 5.
* Two items of one act: same `source.act`, no `posterior`.

## Results

* `clash_everywhere`: wherever both items apply (every device of Rule 5 used in the mouth or the ear canal, and on
  `nostrilsInCavity` in the nostrils), no class honours both. `collide`: the witness, dental impression material
  (the example of tač. a 1), used in the mouth, transient, not surgically invasive.
* `conflict_numberedRulesOnly_distinct` and `conflict_reaches_nostrilsInCavity`: `GenuineConflict` on these two
  combinations (on the second, st. 7 points to b 2 and *specialis* to a 2).
* `settled_reaches_distinct`: on the reading of st. 7 that reaches the items (places distinct), the collision is
  `Settled` for Klasa IIa: no genuine conflict anywhere (`not_genuine_reaches_distinct`).
* `settled_numberedRulesOnly_nostrilsInCavity`: if st. 7 does not reach and a 2 is the narrower item, *specialis*
  settles it for Klasa I (`not_genuine_numberedRulesOnly_nostrilsInCavity`).

So the collision is proved on every reading, but whether the act settles it turns on the reach of čl. 8 st. 7 (and
the nose): the reading of st. 7 that takes it at its words ("više pravila … najstroža pravila koja imaju za
posljedicu razvrstavanje u višu klasu") with the places distinct settles it for Klasa IIa.
-/

namespace BihLaw.Findings.Bih0587CrossCheck

open BihLaw

def pms (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- Where in a body orifice the device is used. -/
inductive Site where
  /-- "u usnoj šupljini do ždrijela" (both items) -/
  | mouthToPharynx
  /-- "u ušnom kanalu do bubnjića" (a 2), "u uhu do bubnjića" (b 2) -/
  | earToDrum
  /-- "u nosnim otvorima" (a 2) -/
  | nostrils
  /-- "u nosnoj šupljini" (b 2), beyond the nostrils -/
  | nasalCavity
  /-- another body orifice (beyond the pharynx, the eye's surface, the urethra, a stoma, …) -/
  | other
  deriving Repr, DecidableEq

/-- čl. 4 st. 3. -/
inductive Duration where
  | transient | shortTerm | longTerm
  deriving Repr, DecidableEq

/-- A device, by the facts Rule 5 uses. -/
structure Situation where
  /-- čl. 2 st. 1 tač. a: "prodiru u tijelo kroz kožu, prirodne ili vještačke otvore" -/
  invasive : Bool
  /-- "koja se koriste u prirodnim tjelesnim otvorima i na otvorima nastalim kirurškom intervencijom na tjelesnoj
  površini" -/
  inOrifice : Bool
  /-- čl. 2 st. 1 tač. c: "prodire u unutrašnjost tijela kroz tjelesnu površinu uz pomoć kirurškog zahvata" -/
  surgical : Bool
  /-- "namijenjena za povezivanje s aktivnim medicinskim sredstvom" -/
  forActive : Bool
  site : Site
  /-- not used by tač. a 2 or b 2 -/
  duration : Duration
  deriving Repr, DecidableEq

inductive Klasa where
  | I | IIa | IIb | III
  deriving Repr, DecidableEq

/-- The class the manufacturer gives the device (čl. 8 st. 8). -/
structure Conduct where
  klasa : Klasa
  deriving Repr, DecidableEq

/-- How "u nosnim otvorima" relates to "u nosnoj šupljini". -/
inductive Nasal where
  | distinct | nostrilsInCavity
  deriving Repr, DecidableEq

/-- How far čl. 8 st. 7 reaches. -/
inductive St7 where
  | reaches | numberedRulesOnly
  deriving Repr, DecidableEq

/-- The lead-in of čl. 13: an invasive device used in a body orifice, other than a surgically invasive one not
meant for connection to an active device. -/
def ruleFive (s : Situation) : Bool :=
  s.invasive && s.inOrifice && !(s.surgical && !s.forActive)

/-- The places of tač. a 2. -/
def placeA2 : Site → Bool
  | .mouthToPharynx | .earToDrum | .nostrils => true
  | _ => false

/-- The places of tač. b 2, on the nasal reading `n`. -/
def placeB2 (n : Nasal) : Site → Bool
  | .mouthToPharynx | .earToDrum | .nasalCavity => true
  | .nostrils => n == .nostrilsInCavity
  | .other => false

/-- čl. 13 tač. a 2. Conditions: the lead-in of čl. 13 and "ako se koriste u usnoj šupljini do ždrijela, u ušnom
kanalu do bubnjića, ili u nosnim otvorima". Duty: "razvrstavaju se u: a) Klasu I". On the reading `reaches`, čl. 8
st. 7 ("primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu klasu") makes it give way to
tač. b 2, the item with the higher class. -/
def classI (r : St7) : Norm Situation Conduct :=
  { source := pms "čl. 13 tač. a 2"
    scope := fun s => (ruleFive s && placeA2 s.site) = true
    yields := fun src => r = .reaches ∧ src = pms "čl. 13 tač. b 2"
    deontic := .duty fun _ c => c.klasa = .I }

/-- čl. 13 tač. b 2. Conditions: the lead-in of čl. 13 and "ako se upotrebljavaju u usnoj šupljini do ždrijela, u
uhu do bubnjića ili u nosnoj šupljini". Duty: "razvrstavaju se u: … b) Klasu IIa". -/
def classIIa (n : Nasal) : Norm Situation Conduct :=
  { source := pms "čl. 13 tač. b 2"
    scope := fun s => (ruleFive s && placeB2 n s.site) = true
    deontic := .duty fun _ c => c.klasa = .IIa }

/-- The witness: dental impression material ("materijali za izradu otisaka u stomatologiji", the example of
tač. a 1), used in the mouth up to the pharynx, transient, invasive through a natural orifice, not surgically
invasive, not meant for connection to an active device. -/
def witness : Situation :=
  { invasive := true, inOrifice := true, surgical := false, forActive := false, site := .mouthToPharynx,
    duration := .transient }

/-- A device of Rule 5 in the nostrils. -/
def inNostrils : Situation := { witness with site := .nostrils }

/-- A device of Rule 5 in the nasal cavity beyond the nostrils. -/
def inNasalCavity : Situation := { witness with site := .nasalCavity }

theorem no_class_honours_both : ∀ c : Conduct, ¬ (c.klasa = .I ∧ c.klasa = .IIa) := by
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  cases h2

/-- Wherever both items apply, on any reading, they collide: no class is both I and IIa. -/
theorem clash_everywhere (r : St7) (n : Nasal) (s : Situation)
    (ha : (classI r).scope s) (hb : (classIIa n).scope s) : Collide (classI r) (classIIa n) s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, no_class_honours_both⟩

/-- Dental impression material used in the mouth falls under both items, on any reading. -/
theorem collide (r : St7) (n : Nasal) : Collide (classI r) (classIIa n) witness :=
  clash_everywhere r n witness rfl rfl

/-- The collision holds whatever the duration: neither item uses it. -/
theorem collide_any_duration (r : St7) (n : Nasal) (d : Duration) :
    Collide (classI r) (classIIa n) { witness with duration := d } :=
  clash_everywhere r n _ rfl rfl

theorem not_moreSpecific_I_distinct (r : St7) : ¬ MoreSpecific (classI r) (classIIa .distinct) :=
  not_moreSpecific_of (t := inNostrils) (show (classI r).scope inNostrils from rfl)
    (by intro h; cases h)

theorem not_moreSpecific_IIa (r : St7) (n : Nasal) : ¬ MoreSpecific (classIIa n) (classI r) :=
  not_moreSpecific_of (t := inNasalCavity) (show (classIIa n).scope inNasalCavity from rfl)
    (by intro h; cases h)

theorem moreSpecific_I_inCavity (r : St7) : MoreSpecific (classI r) (classIIa .nostrilsInCavity) := by
  refine ⟨?_, inNasalCavity, rfl, by intro h; cases h⟩
  intro t h
  simp only [classI, classIIa, Bool.and_eq_true] at h ⊢
  refine ⟨h.1, ?_⟩
  have h2 := h.2
  cases hs : t.site <;> simp_all [placeA2, placeB2]

/-- čl. 8 st. 7, on the reading that reaches the items: Klasa IIa prevails expressly. -/
theorem express_IIa (n : Nasal) : PrevailsBy .express (classIIa n) (classI .reaches) :=
  Or.inl ⟨rfl, rfl⟩

theorem no_yields_numbered : ∀ src, ¬ (classI .numberedRulesOnly).yields src := by
  intro src ⟨h, _⟩
  cases h

/-- Neither item prevails over the other in any way but those the readings give. -/
theorem not_express_I (r : St7) (n : Nasal) : ¬ PrevailsBy .express (classI r) (classIIa n) := by
  intro h
  cases h with
  | inl h => exact h
  | inr h => exact h.1

theorem not_superior (a b : Norm Situation Conduct) (ha : a.source = pms "čl. 13 tač. a 2" ∨
    a.source = pms "čl. 13 tač. b 2") (hb : b.source = pms "čl. 13 tač. a 2" ∨ b.source = pms "čl. 13 tač. b 2")
    (hout : ∀ src, ¬ a.outranks src) : ¬ PrevailsBy .superior a b := by
  intro ⟨h, _⟩
  rcases h with ⟨_, h⟩ | ⟨_, hc, _⟩ | h
  · rcases ha with ha | ha <;> rcases hb with hb | hb <;> rw [ha, hb] at h <;> exact Nat.lt_irrefl _ h
  · rcases ha with ha | ha <;> rw [ha] at hc <;> cases hc
  · exact hout _ h

theorem not_posterior (a b : Norm Situation Conduct)
    (h : a.source.act = b.source.act) : ¬ PrevailsBy .posterior a b :=
  fun hp => hp.2.2.1 h

/-- **st. 7 reaches the items, places distinct**: tač. a 2 gives way to tač. b 2 and nothing points back, so the
collision is settled for Klasa IIa. -/
theorem settled_reaches_distinct : Settled (classIIa .distinct) (classI .reaches) := by
  refine ⟨⟨.express, rfl, express_IIa _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_moreSpecific_I_distinct _ hp.2.2
  | posterior => exact not_posterior _ _ rfl hp
  | superior => exact not_superior _ _ (Or.inl rfl) (Or.inr rfl) (fun _ h => h) hp
  | express => exact not_express_I _ _ hp

theorem not_genuine_reaches_distinct (s : Situation) :
    ¬ GenuineConflictAt (classI .reaches) (classIIa .distinct) s :=
  not_genuine_of_settled (Or.inr settled_reaches_distinct)

/-- **st. 7 orders only numbered rules, places distinct**: the conditions cross (the nostrils in a 2 only, the
nasal cavity in b 2 only) and no clause orders them, so dental impression material used in the mouth must be in
Klasa I and in Klasa IIa. -/
theorem conflict_numberedRulesOnly_distinct :
    GenuineConflict (classI .numberedRulesOnly) (classIIa .distinct) :=
  ⟨witness, collide _ _,
    unsettled_within_act_of_incomparable rfl (not_moreSpecific_I_distinct _) (not_moreSpecific_IIa _ _)
      no_yields_numbered (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- **st. 7 reaches the items, nostrils within the nasal cavity**: st. 7 points to Klasa IIa, *specialis* to
tač. a 2 (strictly narrower); the rules point opposite ways and neither is settled. -/
theorem conflict_reaches_nostrilsInCavity :
    GenuineConflict (classI .reaches) (classIIa .nostrilsInCavity) :=
  ⟨witness, collide _ _,
    fun h => h.2 .express (express_IIa _),
    fun h => h.2 .specialis ⟨rfl, rfl, moreSpecific_I_inCavity _⟩⟩

/-- **st. 7 orders only numbered rules, nostrils within the nasal cavity**: tač. a 2 is strictly narrower and
*specialis* settles the collision for Klasa I. -/
theorem settled_numberedRulesOnly_nostrilsInCavity :
    Settled (classI .numberedRulesOnly) (classIIa .nostrilsInCavity) :=
  settled_specialis_within_act rfl rfl rfl (moreSpecific_I_inCavity _) no_yields_numbered
    (fun _ h => h) (fun _ h => h)

theorem not_genuine_numberedRulesOnly_nostrilsInCavity (s : Situation) :
    ¬ GenuineConflictAt (classI .numberedRulesOnly) (classIIa .nostrilsInCavity) s :=
  not_genuine_of_settled (Or.inl settled_numberedRulesOnly_nostrilsInCavity)

end BihLaw.Findings.Bih0587CrossCheck
