import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3137: address of the person unknown: citizenship ends when the ruling is published in the Službene novine Federacije BiH (FBiH Zakon o državljanstvu čl. 25 st. 2) vs in the Službeni glasnik BiH (Zakon o državljanstvu BiH čl. 24 st. 2)

Formalized in MH-2166, together with its twin BIH-3136. "EL": Zakon o državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16). "SL": Zakon o državljanstvu Bosne i Hercegovine
(official consolidated text, Službeni glasnik BiH 22/16).

* EL čl. 25 st. 2: 'Ako mjesto prebivališta lica iz stava (1) ovog člana nije poznato ili ne može biti utvrđeno, državljanstvo Federacije prestaje danom objave
  rješenja u "Službenim novinama Federacije BiH".'
* SL čl. 24 st. 1: 'Državljanstvo BiH prestaje otpustom, odricanjem ili oduzimanjem, danom dostavljanja rješenja …' St. 2: 'Ako mjesto prebivanja tog lica nije
  poznato, ili ne može biti potvrđeno, državljanstvo BiH prestaje danom objavljivanja rješenja u "Službenom glasniku BiH".'
* The two end together. SL čl. 27: 'Lice koje izgubi državljanstvo jednog entiteta, a ne stekne državljanstvo drugog entiteta gubi državljanstvo BiH. Lice koje izgubi
  državljanstvo BiH istovremeno gubi i državljanstvo entiteta.' EL čl. 2 st. 2: 'Državljanima Bosne i Hercegovine kojima prestane državljanstvo Federacije istovremeno prestaje i
  državljanstvo Bosne i Hercegovine, osim ako ne steknu državljanstvo Republike Srpske.'

**The clash needs the link.** Each law dates its own citizenship. Without čl. 27 each date could stand by itself (`no_collision_if_each_its_own`); that reading is not
taken, because both laws say that the two citizenships end 'istovremeno'.

**Publication in both gazettes on one day** satisfies both (`no_collision_if_same_day`), but neither law orders it.

**Priority.** Different legal orders; SL čl. 1 st. 2 (entity laws must agree with SL) names the law to follow and is no clause by which the rule yields.

Modelling choices.
* The case is a ruling that could take effect when first published: for a release, sent to the Ministry of Civil Affairs more than two months earlier and not
  sent back (SL čl. 32 st. 2, EL čl. 36 st. 1). The rules on entry into force are the subject of other findings.
* Conduct: the day on which the authorities treat each citizenship as ended, `none` while it goes on.
* The witness is a release: the Federal Ministry decides on it, on renunciation and withdrawal the Ministry of Civil Affairs does (EL čl. 33 st. 1 tač. d).
-/

namespace BihLaw.Findings.Bih3137

open BihLaw

inductive Way where
  | release
  | renunciation
  | withdrawal
  | agreement
  deriving DecidableEq, Repr

/-- A ruling that ends the citizenship of a citizen of the Federation. -/
structure Ruling where
  way : Way
  /-- the person's residence is known or can be established -/
  residenceKnown : Bool
  /-- the person acquires the citizenship of the other entity and so keeps that of BiH -/
  otherEntity : Bool
  /-- day of publication in the Službene novine Federacije BiH, if published there -/
  inEntityGazette : Option Date
  /-- day of publication in the Službeni glasnik BiH, if published there -/
  inStateGazette : Option Date
  deriving Repr

/-- The day each citizenship ended. -/
structure Ended where
  entity : Option Date
  bih : Option Date
  deriving Repr

def entityLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- EL čl. 25 st. 2 (quoted above). Condition: the residence is not known. Compliant: the citizenship of the entity ends on the day of publication in the entity's gazette. -/
def byEntityGazette : Norm Ruling Ended :=
  { source := entityLaw "čl. 25 st. 2"
    scope := fun r => r.residenceKnown = false
    deontic := .duty fun r e => e.entity = r.inEntityGazette }

/-- SL čl. 24 st. 2 (quoted above), with `link` for the relation of the two citizenships. Conditions: release, renunciation or withdrawal (st. 1); the citizenship of BiH is
lost, as no other entity's is acquired (čl. 27); the residence is not known. Compliant: the citizenship of BiH ends on the day of publication in the Službeni glasnik BiH. -/
def byStateGazetteWith (link : Ended → Prop) : Norm Ruling Ended :=
  { source := stateLaw "čl. 24 st. 2 i čl. 27"
    scope := fun r => r.way ≠ .agreement ∧ r.otherEntity = false ∧ r.residenceKnown = false
    deontic := .duty fun r e => e.bih = r.inStateGazette ∧ link e }

/-- With čl. 27: the two citizenships end at the same time. -/
def byStateGazette : Norm Ruling Ended := byStateGazetteWith fun e => e.entity = e.bih

theorem genuine {r : Ruling} (hw : r.way ≠ .agreement) (ho : r.otherEntity = false) (hk : r.residenceKnown = false)
    (hd : r.inEntityGazette ≠ r.inStateGazette) : GenuineConflict byEntityGazette byStateGazette :=
  ⟨r, ⟨Norm.applies_of_no_exceptions rfl hk, Norm.applies_of_no_exceptions rfl ⟨hw, ho, hk⟩,
      fun _ h => hd (h.1.symm.trans (h.2.2.trans h.2.1))⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Released, address unknown; published on 1 March in the entity's gazette and on 20 March in that of BiH. -/
def march : Ruling := ⟨.release, false, false, some ⟨2026, 3, 1⟩, some ⟨2026, 3, 20⟩⟩

/-- Witness: `march`. By EL the man stopped being a citizen of the entity on 1 March; by SL he was a citizen of BiH, and so of the entity, until 20 March. -/
theorem conflict : GenuineConflict byEntityGazette byStateGazette :=
  genuine (r := march) (by decide) rfl rfl (by decide)

/-- The same if the ruling appears only in the entity's gazette: by SL the citizenship has not ended at all. -/
theorem conflict_if_never_in_state_gazette : GenuineConflict byEntityGazette byStateGazette :=
  genuine (r := { march with inStateGazette := none }) (by decide) rfl rfl (by decide)

/-- Control: publication in both on one day meets both rules. -/
theorem no_collision_if_same_day (r : Ruling) (h : r.inEntityGazette = r.inStateGazette) : ¬ Collide byEntityGazette byStateGazette r :=
  fun hc => hc.2.2 ⟨r.inEntityGazette, r.inStateGazette⟩ ⟨rfl, rfl, h⟩

/-- Control, the reading not taken: each law dates only its own citizenship. -/
theorem no_collision_if_each_its_own (r : Ruling) : ¬ Collide byEntityGazette (byStateGazetteWith fun _ => True) r :=
  fun hc => hc.2.2 ⟨r.inEntityGazette, r.inStateGazette⟩ ⟨rfl, rfl, trivial⟩

end BihLaw.Findings.Bih3137
