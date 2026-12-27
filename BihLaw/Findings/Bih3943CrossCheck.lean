import BihLaw.Defeasible

/-!
# BIH-3943, cross-check (MH-2639)

Second formalization, written from the claim and the articles in `corpus/` only.

A detainee of the Court of BiH is to be moved to a detention unit in Republika Srpska. The state law lets the Court order it by its own ruling
(čl. 125 st. 1, 2); the RS law obliges the Court to ask the RS minister of justice for consent first (čl. 243 st. 3).

* `conflict`: the state law allows the ruling without that request, if the Court finds one of the two grounds.
* `asking_meets_both`: a Court that asks first breaks neither law; the clash is with what the state law permits.
* `no_collision_if_only_who_decides`: if čl. 125 left the consent to other laws, nothing would collide.
* `settled_if_rs_law_gives_way`: if čl. 2 or čl. 243 st. 5 of the RS law took back its st. 3, the state law would prevail.
* `st5_would_empty_st3`: why that reading is not taken.
-/

namespace BihLaw.Findings.Bih3943CrossCheck

def stateLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera"
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)"
    article := article }

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26"
    article := article }

inductive Court where
  | bih
  /-- 'Osnovni sud i Apelacioni sud Brčko Distrikta' -/
  | brcko
  | entity
  deriving DecidableEq

inductive Destination where
  /-- A detention unit of an institution of Republika Srpska ('Ustanova'). -/
  | rsInstitution
  | fbihInstitution
  | stateInstitution
  /-- A health institution, for treatment. -/
  | healthInstitution
  deriving DecidableEq

structure Situation where
  /-- The court that ordered the detention. -/
  detainedBy : Court
  /-- The court that rules on the transfer: the Court of BiH, or the court it passed the proceedings to (čl. 125 st. 2). -/
  rulingCourt : Court
  /-- The detainee is already held somewhere else ('iz jednog u drugi zavod'). -/
  heldElsewhere : Bool
  destination : Destination

structure Conduct where
  /-- The court makes the ruling on the transfer. -/
  ruling : Bool
  /-- Before that it asked the RS minister of justice for consent. -/
  consentAsked : Bool

/-- Čl. 125 st. 1, first ground. -/
def interestOfProceedings : OpenTerm Situation :=
  { term := "u interesu vođenja krivičnog postupka"
    source := stateLaw "čl. 125 st. 1"
    decidedBy := "the Court of BiH, or the court it passed the proceedings to (čl. 125 st. 2)"
    why := "The law does not say when a transfer serves the proceedings; the court judges it case by case." }

/-- Čl. 125 st. 1, second ground. -/
def securityReasons : OpenTerm Situation :=
  { term := "ako to zahtijevaju sigurnosni razlozi"
    source := stateLaw "čl. 125 st. 1"
    decidedBy := "the Court of BiH, or the court it passed the proceedings to (čl. 125 st. 2)"
    why := "The law does not list the security reasons; the court judges them case by case." }

/-- Čl. 125 st. 1: 'Ako je u interesu vođenja krivičnog postupka ili ako to zahtijevaju sigurnosni razlozi, pritvorenik se može premjestiti iz jednog u
drugi zavod ili na liječenje iz jedne zdravstvene ustanove u drugu zdravstvenu ustanovu bilo kojeg od entiteta.' St. 2: 'Rješenje o premještaju
pritvorenika iz stava (1) ovog člana donosi Sud ili drugi sud u Bosni i Hercegovini kad je na njega Sud prenio vođenje postupka.' The Court is the
Court of BiH (čl. 2 h). The law also covers its detention in an entity's prison (čl. 1 st. 5, čl. 257). It names no consent, and where it wants an
entity's consent it says so (čl. 214 st. 2, 3: 'po prethodnoj saglasnosti ministrastva pravde tog entiteta'). -/
def courtMayTransfer : Norm Situation Conduct :=
  { source := stateLaw "čl. 125 st. 1; čl. 125 st. 2"
    scope := fun s => s.detainedBy = .bih ∧ s.heldElsewhere = true ∧ (interestOfProceedings.Holds s ∨ securityReasons.Holds s)
    deontic := .permission fun _ c => c.ruling = true }

/-- RS čl. 243 st. 3: 'Sud Bosne i Hercegovine, Osnovni sud i Apelacioni sud Brčko Distrikta Bosne i Hercegovine dužni su, prije donošenja rješenja o
određivanju pritvora ili premještaja pritvorenika u Ustanove, tražiti saglasnost ministra, kojom se određuje pritvorska jedinica u koju se pritvoreno
lice može primiti.' The minister is the RS minister of justice (čl. 7 st. 1). Only the limb on transfers is taken. -/
def consentFirst : Norm Situation Conduct :=
  { source := rsLaw "čl. 243 st. 3"
    scope := fun s => (s.rulingCourt = .bih ∨ s.rulingCourt = .brcko) ∧ s.destination = .rsInstitution
    deontic := .duty fun _ c => c.ruling = true → c.consentAsked = true }

/-- A detainee of the Court of BiH held in the Federation is to go to a detention unit in Republika Srpska. -/
def witness : Situation :=
  { detainedBy := .bih, rulingCourt := .bih, heldElsewhere := true, destination := .rsInstitution }

/-- If the Court finds that security requires the transfer, the state law lets it rule at once; the RS law forbids the ruling until the RS minister was
asked. Two legal orders; the clauses of the RS law are weighed in `settled_if_rs_law_gives_way`. -/
theorem conflict (h : securityReasons.Holds witness) : GenuineConflict courtMayTransfer consentFirst := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr h⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    ⟨true, false⟩, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [courtMayTransfer, consentFirst, stateLaw, rsLaw]) (fun h => h) (fun h => h)⟩
  intro h; cases h rfl

/-- The same on the other ground. -/
theorem conflict_interest (h : interestOfProceedings.Holds witness) : GenuineConflict courtMayTransfer consentFirst := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl h⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    ⟨true, false⟩, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [courtMayTransfer, consentFirst, stateLaw, rsLaw]) (fun h => h) (fun h => h)⟩
  intro h; cases h rfl

/-- A ruling made after the request is allowed by the one law and meets the other. -/
theorem asking_meets_both : ∃ c : Conduct, c.ruling = true ∧ (c.ruling = true → c.consentAsked = true) :=
  ⟨⟨true, true⟩, rfl, fun _ => rfl⟩

/-- Čl. 125 read as naming only the grounds and the body that decides, leaving other conditions to other laws. -/
def courtMayTransferAsOtherLawsProvide : Norm Situation Conduct :=
  { courtMayTransfer with deontic := .permission fun s c => c.ruling = true ∧ (s.destination = .rsInstitution → c.consentAsked = true) }

/-- Control: on that reading nothing collides. Against it: čl. 214 names a consent where the law wants one. -/
theorem no_collision_if_only_who_decides (s : Situation) : ¬ Collide courtMayTransferAsOtherLawsProvide consentFirst s := by
  rintro ⟨_, hb, c, ⟨_, hc⟩, hn⟩
  exact hn fun _ => hc hb.1.2

/-- RS čl. 2: the law applies to persons in its institutions 'ako drugim zakonom nije drugačije propisano'; čl. 243 st. 5: 'Na izvršenje kazne zatvora i mjere
pritvora koje je izrekao Sud Bosne i Hercegovine primjenjuje se Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera'.
Here both are read as also taking back st. 3. -/
def consentFirstUnlessStateLaw : Norm Situation Conduct :=
  { consentFirst with yields := fun src => src.act = "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera" }

/-- Control: on that reading the RS rule gives way and the collision is no defect. -/
theorem settled_if_rs_law_gives_way : Settled courtMayTransfer consentFirstUnlessStateLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, consentFirstUnlessStateLaw, consentFirst, courtMayTransfer, stateLaw, rsLaw])
  | posterior => exact absurd h.1 (by simp [SameOrder, consentFirstUnlessStateLaw, consentFirst, courtMayTransfer, stateLaw, rsLaw])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, consentFirstUnlessStateLaw, consentFirst, courtMayTransfer, stateLaw, rsLaw])
    · exact absurd h.1 (by simp [consentFirstUnlessStateLaw, consentFirst, courtMayTransfer, stateLaw, rsLaw])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- St. 3 with st. 5 as an exception for every detention ordered by the Court of BiH. -/
def consentFirstExceptStateDetention : Norm Situation Conduct :=
  { consentFirst with exceptions := [{ source := rsLaw "čl. 243 st. 5", holds := fun s => s.detainedBy = .bih }] }

/-- Why the reading is not taken: st. 3 names the Court of BiH first, and with st. 5 as an exception it would bind that Court for none of its own
detainees. St. 3 and 5 stand in one article, so the rule on consent is what the RS law keeps for itself beside st. 5 (an inference). -/
theorem st5_would_empty_st3 (s : Situation) (h : s.detainedBy = .bih) : ¬ consentFirstExceptStateDetention.applies s :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_self _ _, h⟩

end BihLaw.Findings.Bih3943CrossCheck
