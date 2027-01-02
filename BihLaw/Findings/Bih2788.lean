import BihLaw.Defects

/-!
# BIH-2788 (rejected): ammunition for an air weapon of category D on a certificate of report (čl. 11a st. 2), Zeničko-dobojski kanton: no dead rule

Formalized in MH-1988. Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst,
1/14, 13/18 (the amendments are applied in `corpus/`).

**The text.**
* čl. 11a st. 2 (as written by 13/18 čl. 6): 'Municija za oružje iz kategorije C i vazdušno oružje iz kategorije D može se nabavljati na osnovu potvrde o
  prijavi.'
* čl. 16 st. 5: 'Za prijavljeno oružje iz stava (1) ovog člana nadležna policijska stanica izdaje potvrdu o prijavi oružja'. St. 1 names category C, stun guns
  and sprays; čl. 6b st. 1 tač. d says that an air weapon of category D needs no report. So no such certificate is issued today.

**Why the rule has cases.** Until 13/18 (published 27. 9. 2018, in force on the eighth day) every air weapon was category D (čl. 6a: 'Kategorija D: 1) vazdušno
oružje') and had to be reported. Čl. 16 in the consolidated text of 9/13 (read in MH-1988 in the gazette issue from which `corpus/` takes the base; 13/18 čl. 8
changed it):
* st. 1: 'Vazdušno oružje, dijelovi za vazdušno oružje i oružje s tetivom mogu nabavljati i držati samo sportske streljačke organizacije i njihovi članovi.'
* st. 3: who acquires a weapon of st. 1 and 2 must, 'osim oružja s tetivom', report it within eight days.
* st. 6: 'Za prijavljeno oružje iz stava (1) i (2) ovog člana nadležna policijska stanica izdaje potvrdu o prijavi oružja'.
13/18 took weak air weapons out of the report and has no transitional rule; no provision of the law puts an end to the earlier certificates or gives them a
term (a weapon licence has one, čl. 12 st. 5). So a club member who reported a weak air rifle before October 2018 has a certificate for a category D weapon.
That the old certificate still is 'potvrda o prijavi' in čl. 11a st. 2 is an inference; `dead_if_only_new_certificates` is the other reading.
-/

namespace BihLaw.Findings.Bih2788

/-- An air weapon. Energy in tenths of a joule, speed in m/s, calibre in tenths of a millimetre. -/
structure AirWeapon where
  energy : Nat
  speed : Nat
  calibre : Nat

/-- How 'energy ili speed i calibre' is grouped in the two classes (the question of BIH-2787). -/
inductive Grouping where
  | withSpeed
  | forBoth

/-- čl. 6a category C item 5. -/
def AirC : Grouping → AirWeapon → Prop
  | .withSpeed, w => 105 ≤ w.energy ∨ (200 ≤ w.speed ∧ 45 < w.calibre)
  | .forBoth, w => (105 ≤ w.energy ∨ 200 ≤ w.speed) ∧ 45 < w.calibre

/-- čl. 6a category D item 1. -/
def AirD : Grouping → AirWeapon → Prop
  | .withSpeed, w => w.energy < 105 ∨ (w.speed < 200 ∧ w.calibre ≤ 45)
  | .forBoth, w => (w.energy < 105 ∨ w.speed < 200) ∧ w.calibre ≤ 45

/-- The certificate of report the owner has for the weapon. -/
inductive Certificate where
  | none
  /-- issued under čl. 16 st. 6 as it stood before 13/18 -/
  | before1318
  /-- issued under čl. 16 st. 5 as it stands -/
  | since1318

/-- An owner who buys ammunition for an air weapon. -/
structure Case where
  weapon : AirWeapon
  /-- a sports shooting organization or its member -/
  sportsShooter : Bool
  certificate : Certificate

/-- Readings: the grouping, and whether a certificate issued before 13/18 still counts. -/
structure Reading where
  grouping : Grouping
  oldCounts : Bool

/-- The owner has a certificate of report that the law provides for. Before 13/18: any air weapon, held by sports shooters (old čl. 16 st. 1, 3, 6).
Since: only an air weapon of category C (čl. 16 st. 1, 5). -/
def HasCertificate (r : Reading) (s : Case) : Prop :=
  match s.certificate with
  | .none => False
  | .before1318 => r.oldCounts = true ∧ s.sportsShooter = true
  | .since1318 => AirC r.grouping s.weapon

/-- čl. 11a st. 2, the half on air weapons of category D (quoted above). Conditions: such a weapon, and a certificate of report for it. Conduct: whether the
owner acquires the ammunition. -/
def ammunition (r : Reading) : Norm Case Bool :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
                gazette := "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18", article := "čl. 11a st. 2" }
    scope := fun s => AirD r.grouping s.weapon ∧ HasCertificate r s
    deontic := .permission fun _ c => c = true }

/-- A member of a shooting club with a 4,5 mm air rifle of 7,5 J and 170 m/s, reported before October 2018. -/
def clubRifle : Case := { weapon := ⟨75, 170, 45⟩, sportsShooter := true, certificate := .before1318 }

/-- The rule has a case on either grouping of the two classes. -/
theorem not_dead (g : Grouping) : ¬ DeadRule (ammunition ⟨g, true⟩) := by
  refine not_deadRule_of_scope (s := clubRifle) ⟨?_, rfl, rfl⟩
  cases g
  · exact Or.inl (by decide)
  · exact ⟨Or.inl (by decide), by decide⟩

/-! ## Controls -/

/-- The claim of the finding, on the readings not taken: if only certificates issued under the present čl. 16 counted and the calibre divided the classes, the rule
would be dead. -/
theorem dead_if_only_new_certificates : DeadRule (ammunition ⟨.forBoth, false⟩) := by
  intro s ⟨hD, hc⟩
  cases h : s.certificate <;> simp only [HasCertificate, h] at hc
  · exact Bool.noConfusion hc.1
  · exact absurd hc.2 (Nat.not_lt.mpr hD.2)

/-- On the other grouping the rule has a case even with new certificates only: the weapon in both classes of BIH-2787. -/
theorem not_dead_if_classes_overlap : ¬ DeadRule (ammunition ⟨.withSpeed, false⟩) :=
  not_deadRule_of_scope (s := { weapon := ⟨153, 190, 45⟩, sportsShooter := false, certificate := .since1318 })
    ⟨Or.inr (by decide), Or.inl (by decide)⟩

end BihLaw.Findings.Bih2788
