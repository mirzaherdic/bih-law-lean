import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0092, cross-check (MH-325)

Second formalization, written without reading `BihLaw.Findings.Bih0092` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26; čl. 56, 67, 170, 171 are as in 27/17) and
`corpus/fbih/zakon-o-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine/` (75/17, no amending act).

**The provisions.** Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26):

* čl. 170 st. 1: "Agencija može imenovati eksternog upravnika kada … ocijeni da mjera rane
  intervencije iz člana 166. ovog zakona nije dovoljna …"; čl. 171 st. 2: "Eksternog upravnika
  imenuje i razrješava Agencija."; čl. 173 st. 2: on the decision the powers of the management and
  supervisory board pass to the external administrator.
* čl. 171 st. 8: "Na eksternog upravnika primjenjuju se odredbe ovoga zakona koje se odnose na
  odredbe člana 67. stav (1) ovoga zakona i odredbe čl. 55. i 56. ovoga zakona."
* čl. 56 st. 9: "Članovi nadzornog odbora banke solidarno odgovaraju banci za štetu koja nastane kao
  poslјedica činjenja, nečinjenja ili propuštanja ispunjavanja njihovih dužnosti, osim ako ne dokažu
  da su u ispunjavanju svojih dužnosti obavlјanja nadzora nad upravlјanjem bankom postupali savjesno
  u skladu sa profesionalnim i etičkim standardima propisanim podzakonskim aktima Agencije."
* čl. 254: in force on the eighth day after publication (published 12. 4. 2017, so 20. 4. 2017).

Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (Službene novine Federacije BiH 75/17):

* čl. 8 st. 2: "Agencija, direktor, zamjenik direktora i ovlaštena lica u Agenciji, lica koja je
  Agencija imenovala za savjetnike, privremene/eksterne upravnike, posebne upravnike ili likvidatore,
  … ne odgovaraju za štetu koja nastane prilikom obavlјanja dužnosti u primjeni propisa kojima se
  uređuju banke, …, osim ako se u odgovarajućem postupku pred nadležnim organom pravomoćnom odlukom
  dokaže da su određenu radnju iz koje je nastupila štetna poslјedica učinili ili propustili učiniti
  namjerno ili grubom nepažnjom."
* čl. 52: procedures begun before the law entered into force are finished under the old law.
* čl. 54: in force on the eighth day after publication (published 4. 10. 2017, so 12. 10. 2017).

**The collision.** An external administrator appointed by the Agency in a bank, while running it
(ZoB čl. 176), fails in a duty through ordinary negligence and the bank suffers damage; the bank sues
him. He cannot prove that he acted conscientiously. Under ZoB čl. 171 st. 8 with čl. 56 st. 9 he is
liable to the bank (liability with the burden on him to prove conscientious conduct). Under čl. 8
st. 2 of the Agency law he is not liable, since what is proven is neither intent nor gross
negligence. No judgment of the court honours both.

**Priority.** Both are laws of the Federation, different acts. Čl. 56 st. 9 as applied by čl. 171
st. 8 governs only damage an external administrator causes the bank by failing in his duties, which
falls within čl. 8 st. 2 (damage arising while any appointed person performs duties under the banking
laws): *lex specialis* points to the Zakon o bankama. The Agency law entered into force later
(12. 10. 2017 against 20. 4. 2017): *lex posterior* points to čl. 8 st. 2. Neither text says which
prevails. Genuine (`unsettled_specialis_posterior`).

**Readings.**

* "odredbe čl. 55. i 56." in čl. 171 st. 8 are read as the whole of čl. 56, liability in st. 9
  included; the article names no paragraph of čl. 56, while it does restrict čl. 67 to st. 1 (so the
  liability rule of management, čl. 67 st. 3, is not imported). "solidarno" has no object for a sole
  external administrator; the liability itself remains.
* Liability under čl. 56 st. 9 is modelled as: liable when the duty was not met and damage followed,
  unless he proves conscientious conduct; čl. 8 st. 2 as: liable only when intent or gross negligence
  is established by a final decision. The witness is ordinary negligence, which the court finds, with
  no proof of conscientious conduct. Whether the damages suit itself is the "odgovarajući postupak"
  does not matter for the witness (no intent or gross negligence is proven anywhere).
* "prilikom obavlјanja dužnosti u primjeni propisa kojima se uređuju banke" is met by an external
  administrator running the bank under ZoB čl. 171–177.
-/

namespace BihLaw.Findings.Bih0092CrossCheck

open BihLaw

/-- The degree of fault of the conduct from which the damage followed. -/
inductive Fault where
  | none
  | ordinary
  | gross
  | intent
  deriving Repr, DecidableEq

/-- A claim of a bank for damage caused by the external administrator the Agency appointed in it. -/
structure Situation where
  /-- the defendant was appointed external administrator of the bank by the Agency (čl. 170, 171) -/
  externalAdministrator : Bool
  /-- the damage arose while he performed his duties under the banking laws -/
  inPerformanceOfDuties : Bool
  /-- the damage followed from an act or omission of his in breach of those duties -/
  breachOfDuty : Bool
  /-- the damaged party is the bank -/
  damageToBank : Bool
  /-- his fault as found -/
  fault : Fault
  /-- the fault is established by a final decision in the appropriate proceedings -/
  faultFinallyEstablished : Bool
  /-- he proved that he acted conscientiously (čl. 56 st. 9) -/
  provedConscientious : Bool
  /-- Agency law čl. 52: the procedure began before that law entered into force -/
  begunUnderOldLaw : Bool
  deriving Repr, DecidableEq

/-- The court's judgment on the claim. -/
structure Conduct where
  liable : Bool
  deriving Repr, DecidableEq

def agencyAct : String := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine"

def agencySrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := agencyAct,
    gazette := "Službene novine Federacije BiH 75/17", article }

def zobSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- Intent or gross negligence. -/
def serious : Fault → Bool
  | .gross => true
  | .intent => true
  | _ => false

/-- čl. 52 of the Agency law. -/
def transitional : Exception Situation :=
  { source := agencySrc "čl. 52", holds := fun s => s.begunUnderOldLaw = true }

/-- ZoB čl. 171 st. 8 with čl. 56 st. 9. Conditions: an external administrator; damage to the bank
following from his act or omission in breach of his duties. Duty of the court: he is liable unless he
proves he acted conscientiously. -/
def zobLiability : Norm Situation Conduct :=
  { source := zobSrc "čl. 171 st. 8, čl. 56 st. 9",
    enacted := 20170420,
    scope := fun s => s.externalAdministrator = true ∧ s.inPerformanceOfDuties = true ∧
      s.breachOfDuty = true ∧ s.damageToBank = true,
    deontic := .duty fun s c => c.liable = !s.provedConscientious }

/-- Zakon o Agenciji čl. 8 st. 2. Conditions: a person the Agency appointed as external
administrator; damage arising while he performs duties under the banking laws. Duty of the court:
not liable unless intent or gross negligence is established by a final decision. Exception: čl. 52. -/
def immunity : Norm Situation Conduct :=
  { source := agencySrc "čl. 8 st. 2",
    enacted := 20171012,
    scope := fun s => s.externalAdministrator = true ∧ s.inPerformanceOfDuties = true,
    exceptions := [transitional],
    deontic := .duty fun s c => c.liable = (serious s.fault && s.faultFinallyEstablished) }

/-- The witness: ordinary negligence in breach of a duty, damage to the bank, found by a final
judgment, no proof of conscientious conduct. -/
def witness : Situation :=
  { externalAdministrator := true, inPerformanceOfDuties := true, breachOfDuty := true,
    damageToBank := true, fault := .ordinary, faultFinallyEstablished := true,
    provedConscientious := false, begunUnderOldLaw := false }

theorem collide : Collide zobLiability immunity witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp [zobLiability] at he
  · intro e he
    simp [immunity] at he
    subst he
    simp [transitional, witness]
  · intro c ⟨h1, h2⟩
    simp [witness, serious] at h1 h2
    rw [h1] at h2
    cases h2

/-- ZoB čl. 171 st. 8 with čl. 56 st. 9 is strictly narrower than čl. 8 st. 2. -/
theorem zob_special : PrevailsBy .specialis zobLiability immunity := by
  refine ⟨rfl, rfl, fun _ h => ⟨h.1, h.2.1⟩, ?_⟩
  exact ⟨{ witness with damageToBank := false }, ⟨rfl, rfl⟩, fun h => by simp [zobLiability] at h⟩

/-- The Agency law is the later act. -/
theorem immunity_later : PrevailsBy .posterior immunity zobLiability := by
  refine ⟨rfl, rfl, ?_, by decide, by decide⟩
  simp [immunity, zobLiability, agencySrc, zobSrc, agencyAct]

theorem unsettled : ¬ Settled zobLiability immunity ∧ ¬ Settled immunity zobLiability :=
  unsettled_specialis_posterior zob_special immunity_later

/-- An external administrator negligently (not grossly) fails in a duty and the bank suffers damage;
he cannot prove he acted conscientiously. ZoB čl. 171 st. 8 with čl. 56 st. 9 makes him liable to the
bank; Zakon o Agenciji čl. 8 st. 2 exempts him, as neither intent nor gross negligence is proven. The
earlier special law and the later general one point opposite ways. -/
theorem conflict : GenuineConflict zobLiability immunity :=
  ⟨witness, collide, unsettled⟩

/-- Where intent or gross negligence is finally established, both norms make him liable (if he cannot
prove conscientious conduct): the collision is the band of ordinary negligence. -/
theorem agree_on_gross (s : Situation) (hf : serious s.fault = true)
    (he : s.faultFinallyEstablished = true) (hp : s.provedConscientious = false) :
    ¬ Deontic.Clash zobLiability.deontic immunity.deontic s := by
  intro h
  apply h ⟨true⟩
  simp [zobLiability, immunity, hf, he, hp]

end BihLaw.Findings.Bih0092CrossCheck
