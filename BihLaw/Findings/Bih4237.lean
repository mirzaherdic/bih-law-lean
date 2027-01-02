import BihLaw.Defeasible

/-!
# BIH-4237: a prisoner put apart in a special room by an officer until the disciplinary procedure opens (house rules of the prison in Sarajevo čl. 76 st. 1, 4) vs serving apart only for health or where a law provides it (FBiH law on the execution of criminal sanctions čl. 15 st. 2, 99 st. 1, 6)

Formalized in MH-3684. The law's norm and the lemma `genuine_against_law` also serve BIH-4238 (the same shape in the house rules of Zenica).

House rules of 4. 10. 2024, čl. 76:
* st. 1: 'Osuđena osoba koja je počinila teški disciplinski prekršaj, a ovlaštena službena osoba procjeni da bi osuđena osoba svojim boravkom u
  kolektivu ugrozila sigurnost zavoda, ta osoba se izdvaja u posebnu prostoriju, do pokretanja disciplinskog postupka.'
* st. 3: 'Boravak u ovoj prostoriji uračunava se u dane izrečene disciplinske mjere.'
* st. 4: 'Ako osuđena osoba poslije redovnog radnog vremena, nedjeljom ili u neradne dane izvrši težu povredu ovog pravilnika dežurni zavoda može je
  izdvojiti u posebnu prostoriju zavoda i odmah o tome obavijestiti direktora zavoda.'

Law (44/98, 42/99, 12/09, 42/11, 39/24):
* čl. 15 st. 1: 'Osuđene osobe izdržavaju kaznu zatvora, u pravilu, skupno.' St. 2: 'Kada to zahtijeva zdravstveno stanje osuđene osobe ili kad je to
  predviđeno zakonom može se odrediti da osuđena osoba izdržava kaznu odvojeno od ostalih.'
* čl. 99 st. 1: for prisoners who 'predstavljaju ozbiljnu opasnost za sigurnost osoba i imovine ustanove, može se odrediti mjera usamljenja u trajanju
  do jedne šestine izrečene kazne, s tim da usamljenje ne može neprekidno trajati duže od tri mjeseca'; st. 6: 'Rješenje … donosi rukovodilac ustanove uz
  saglasnost Federalnog ministarstva'.
* čl. 96 st. 2 and 97 st. 1: solitary confinement up to 20 days, a penalty imposed by the commission.

**Readings (`Reading`).**
* Čl. 15 st. 2 names the only cases of serving apart: read a contrario from 'kada … ili kad'. St. 1 makes serving together the rule.
* `servesApart`: what is 'izdržava kaznu odvojeno od ostalih'. Taken: any time in a room away from the others. If keeping order until the procedure
  opens is no way of serving the sentence, nothing collides (`no_collision_if_keeping_order`). If only a short time is none, the rule still collides, as it
  sets no maximum (`conflict_if_a_day_is_tolerated`); čl. 75 st. 7 even has the complaint served 24 hours before the procedure opens.
* `byRule`: what else counts as 'predviđeno zakonom'. Taken: nothing below a law. The law tells 'zakonima' from 'propisima donesenim na osnovu tih zakona'
  (čl. 16). Čl. 100 st. 1 lets house rules regulate 'bliže' order, discipline and 'postupak za izricanje … mjere usamljenja'; it provides no separation. If it did, nothing
  would collide (`no_collision_if_house_rules_count`).

Modelling choices.
* St. 1 orders the separation ('se izdvaja') and st. 4 allows it. An order to separate allows it too, so both are one permission here.
* The separations the law provides are given at their widest: the penalty and the isolation are taken as complied with whenever the right body, and for
  isolation the consent, is there. Separate quarters of women and of minors (čl. 15 st. 3, 4) part groups, not one prisoner.
* The rulebook of the Minister 15/99, which čl. 73 of the house rules applies to the procedure, was not available. It is no law either.
-/

namespace BihLaw.Findings.Bih4237

open BihLaw

inductive Prison where
  | sarajevo
  | zenica
  deriving DecidableEq, Repr

/-- A prisoner serving a prison sentence, at the moment somebody thinks of putting them apart. -/
structure Situation where
  prison : Prison
  /-- law čl. 15 st. 2: 'kada to zahtijeva zdravstveno stanje osuđene osobe' -/
  healthRequires : Bool
  /-- Sarajevo čl. 76 st. 1, 4: a serious disciplinary breach -/
  seriousBreach : Bool
  /-- Sarajevo čl. 76 st. 1: an authorised officer has judged that staying with the others would endanger the safety of the prison -/
  officerSeesDanger : Bool
  /-- Sarajevo čl. 76 st. 4: after working hours, on a Sunday or a day off -/
  outsideWorkingHours : Bool
  /-- Sarajevo čl. 76 st. 1: 'do pokretanja disciplinskog postupka' -/
  procedureOpened : Bool
  /-- Zenica čl. 173 st. 1: keeps disturbing the security of the prison and endangering other prisoners and property -/
  keepsEndangering : Bool
  deriving DecidableEq, Repr

inductive Body where
  | officer
  | treatmentSector
  | commission
  | director
  deriving DecidableEq, Repr

/-- What is done with the prisoner. -/
structure Conduct where
  /-- put in a room away from the rest of the prisoners -/
  apart : Bool
  /-- alone there, not in a group -/
  alone : Bool
  decidedBy : Body
  /-- the Federal Ministry has consented -/
  ministryConsents : Bool
  hours : Nat
  deriving DecidableEq, Repr

structure Reading where
  servesApart : Situation → Conduct → Prop
  byRule : Situation → Conduct → Prop

/-- The readings taken. -/
def plain : Reading := { servesApart := fun _ c => c.apart = true, byRule := fun _ _ => False }

def executionLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

/-- The separations the law itself provides: isolation by the director with the Ministry's consent (čl. 99 st. 1, 6), and solitary confinement
imposed by the commission (čl. 96 st. 2, 97 st. 1). -/
def ProvidedByLaw (c : Conduct) : Prop :=
  (c.decidedBy = .director ∧ c.ministryConsents = true) ∨ c.decidedBy = .commission

/-- Law čl. 15 st. 2 with čl. 96, 97 and 99 (quoted above). It governs every prisoner serving a sentence: one who serves apart does so for health or
because a law provides it. -/
def apartOnlyByLaw (r : Reading) : Norm Situation Conduct :=
  { source := executionLaw "čl. 15 st. 2, čl. 99 st. 1 i 6", enacted := 19981201
    scope := fun _ => True
    deontic := .duty fun s c => r.servesApart s c → s.healthRequires = true ∨ ProvidedByLaw c ∨ r.byRule s c }

/-- The shape shared with BIH-4238: a house rule that allows, in `s`, a separation the law does not. House rules are a bylaw, so no rule reconciles them. -/
theorem genuine_against_law {p : Norm Situation Conduct} {allows : Situation → Conduct → Prop} {r : Reading} (s : Situation) (c : Conduct)
    (hp : p.applies s) (hd : p.deontic = .permission allows) (hc : allows s c)
    (hn : ¬ (r.servesApart s c → s.healthRequires = true ∨ ProvidedByLaw c ∨ r.byRule s c))
    (hr : p.source.rank = .bylaw) (hy : ∀ src, ¬ p.yields src) : GenuineConflict p (apartOnlyByLaw r) := by
  refine ⟨s, ⟨hp, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_rank_ne (by rw [hr]; show Rank.bylaw ≠ Rank.law; decide) (hy _) (fun h => h)⟩
  rw [hd]
  exact ⟨c, hc, hn⟩

/-- The control of that shape: where the reading leaves no allowed separation unlawful, nothing collides. -/
theorem no_collision_of_lawful {p : Norm Situation Conduct} {allows : Situation → Conduct → Prop} {r : Reading} (s : Situation)
    (hd : p.deontic = .permission allows)
    (h : ∀ c, p.applies s → allows s c → r.servesApart s c → s.healthRequires = true ∨ ProvidedByLaw c ∨ r.byRule s c) :
    ¬ Collide p (apartOnlyByLaw r) s := by
  intro ⟨hp, _, hclash⟩
  rw [hd] at hclash
  obtain ⟨c, hc, hn⟩ := hclash
  exact hn (h c hp hc)

def houseRules (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo"
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024", article }

/-- What čl. 76 allows: an officer puts the prisoner in the special room. No maximum is set and nobody has to consent. -/
def AllowedByHouseRules (_ : Situation) (c : Conduct) : Prop := c.apart = true ∧ c.decidedBy = .officer

/-- House rules čl. 76 st. 1 and 4 (quoted above). Conditions: this prison, a serious breach, and either the officer's judgment of danger while the
procedure is not open (st. 1), or a breach outside working hours (st. 4). -/
def specialRoom : Norm Situation Conduct :=
  { source := houseRules "čl. 76 st. 1 i 4", enacted := 20241004
    scope := fun s => s.prison = .sarajevo ∧ s.seriousBreach = true ∧
      ((s.officerSeesDanger = true ∧ s.procedureOpened = false) ∨ s.outsideWorkingHours = true)
    deontic := .permission AllowedByHouseRules }

/-- A healthy prisoner who took part in a fight on a working day; the officer judges that among the others they would endanger the prison. -/
def afterFight : Situation :=
  { prison := .sarajevo, healthRequires := false, seriousBreach := true, officerSeesDanger := true, outsideWorkingHours := false
    procedureOpened := false, keepsEndangering := false }

/-- Two days alone in the special room on the officer's decision; the Ministry was not asked. -/
def twoDaysByOfficer : Conduct := { apart := true, alone := true, decidedBy := .officer, ministryConsents := false, hours := 48 }

theorem applies_afterFight : specialRoom.applies afterFight :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩

/-- After a fight the officer puts the prisoner alone in the special room, where they stay two days until the procedure opens. Čl. 76 st. 1 of the house
rules provides for it. The law lets a prisoner serve apart only for health, which does not ask for it here, or where a law provides it: by isolation, which the
director orders with the Ministry's consent, or by the commission's penalty. Neither was ordered. A bylaw against its law: no rule reconciles them. -/
theorem conflict : GenuineConflict specialRoom (apartOnlyByLaw plain) :=
  genuine_against_law afterFight twoDaysByOfficer applies_afterFight rfl ⟨rfl, rfl⟩
    (by simp [plain, afterFight, twoDaysByOfficer, ProvidedByLaw]) rfl (fun _ h => h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (apartOnlyByLaw plain) specialRoom afterFight :=
  (superior_beats_posterior (a := apartOnlyByLaw plain) (b := specialRoom) (s := afterFight) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) applies_afterFight).2

/-! ## Controls -/

/-- If keeping a prisoner apart under čl. 76 is keeping order and not a way of serving the sentence, nothing collides. -/
theorem no_collision_if_keeping_order (r : Reading) (h : ∀ s c, AllowedByHouseRules s c → ¬ r.servesApart s c) (s : Situation) :
    ¬ Collide specialRoom (apartOnlyByLaw r) s :=
  no_collision_of_lawful s rfl fun c _ hc hs => absurd hs (h s c hc)

/-- If the law tolerates up to a day apart, the house rule still collides: it sets no maximum. -/
theorem conflict_if_a_day_is_tolerated :
    GenuineConflict specialRoom (apartOnlyByLaw { plain with servesApart := fun _ c => c.apart = true ∧ 24 < c.hours }) :=
  genuine_against_law afterFight twoDaysByOfficer applies_afterFight rfl ⟨rfl, rfl⟩
    (by simp [plain, afterFight, twoDaysByOfficer, ProvidedByLaw]) rfl (fun _ h => h)

/-- If a separation in the house rules counted as 'predviđeno zakonom' (through čl. 100 st. 1), nothing would collide. -/
theorem no_collision_if_house_rules_count (r : Reading) (h : ∀ s c, AllowedByHouseRules s c → r.byRule s c) (s : Situation) :
    ¬ Collide specialRoom (apartOnlyByLaw r) s :=
  no_collision_of_lawful s rfl fun c _ hc _ => Or.inr (Or.inr (h s c hc))

/-- Where health asks for the separation, nothing collides. -/
theorem no_collision_for_health (r : Reading) (s : Situation) (h : s.healthRequires = true) :
    ¬ Collide specialRoom (apartOnlyByLaw r) s :=
  no_collision_of_lawful s rfl fun _ _ _ _ => Or.inl h

end BihLaw.Findings.Bih4237
