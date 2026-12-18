import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0511: the UIO's rješenje on a third party's claim against a seizure: "nije dozvoljena žalba" (UIO, Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 40 st. 2, čl. 6 st. 2) vs an appeal within 15 days against every first-instance UIO rješenje (Zakon o postupku indirektnog oporezivanja čl. 136), which applies in enforcement with only the exceptions of the Zakon o postupku prinudne naplate (čl. 22 st. 1–2)

Zakon o postupku indirektnog oporezivanja (ZPIO; Službeni glasnik BiH 89/05, 100/13; 100/13 changed only čl. 10, 11
and 52, so čl. 136 is the 89/05 text). Zakon o postupku prinudne naplate indirektnih poreza (ZPNIP; Službeni glasnik
BiH 89/05, 62/11; the Parliamentary Assembly's unofficial consolidated text of October 2016; no amending act after 62/11
in the gazette's act lists to 2026). The Director's Pravilnik o provođenju postupka prinudne naplate indirektnih poreza
(Službeni glasnik BiH 35/20, issue of 19.6.2020, in force on the eighth day, čl. 95; no amending act), adopted under
ZPNIP čl. 23 st. 3 ('UIO je ovlašten da donosi propise za daljnje provođenje prinudne naplate indirektnih poreza'). All
three govern together from 27.6.2020 to this day. Formalized in MH-583.

ZPIO čl. 136: 'Protiv svakog prvostepenog rješenja koje donese UIO ili radnji koje utiču na pravni status lica, izuzev
razreza koji su sačinjeni umjesto poreznih prijava indirektnih poreza koje nisu dostavljene u zakonom ostavljenom roku,
može se podnijeti žalba u roku od 15 dana od dana uručenja rješenja, osim ako ovim ili bilo kojim drugim zakonom koji se
odnosi na indirektne poreze nije drugačije propisano.'
ZPNIP čl. 22 st. 1: 'Zakon o postupku indirektnog oporezivanja primjenjuje se kod sankcija i upravnih radnji, s
ograničenjima i izuzecima koji su propisani ovim zakonom.' St. 2: 'Protiv naloga za prinudnu naplatu, pisane izjave o
zapljeni i odluke o prodaji ne može se uložiti žalba. …' St. 6: 'Izuzetno od stava (2) ovog člana, na rješenja o
odbijanju uloženih prigovora može se uložiti žalba.' čl. 8 st. 1: 'Treća strana, koja smatra da zapljena narušava njeno
pravo vlasništva ili neko drugo pravo …, može podnijeti zahtjev za potraživanje treće strane UIO.'; st. 2: collection
from that property 'privremeno se obustavlja sve dok se zahtjev ne riješi'. čl. 2 st. 3: 'Principi i rješenja koja su
propisana Zakonom o postupku indirektnog oporezivanja … primjenjuju se na postupke prinudne naplate kada se smatra
potrebnim i saglasno ovom zakonu.' čl. 2 st. 4: the Zakon o upravnom postupku does not apply.
Rulebook čl. 39: the third party may lodge its claim with the UIO 'prije pokretanja postupka pred nadležnim sudom'.
čl. 40 st. 1: 'Odluku o zahtjevu za potraživanje prava treće strane donosi šef grupe za prinudnu naplatu u formi
rješenja u roku od 60 dana od dana prijema zahtjeva.' St. 2: 'Protiv rješenja iz stava (1) ovog člana nije dozvoljena
žalba, ali se može pokrenuti parnični postupak pred Sudom Bosne i Hercegovine.' čl. 6 st. 2: 'Na odluke šefa
organizacione jedinice za prinudnu naplatu dozvoljena je žalba osim na odluku o zahtjevu za potraživanje prava treće
strane propisanu odredbom člana 40. stav (1) ovog Pravilnika.'

Modelling choices.
* Situation: a decision of the UIO; whether it is a first-instance rješenje (or an act affecting a person's legal
  status) of the UIO; whether it is the razrez made in place of a return not filed in time (excluded by čl. 136 itself);
  whether it was made in the enforced collection of indirect taxes; whether it decides a third party's claim against a
  seizure (ZPNIP čl. 8, rulebook čl. 39–40); whether it is one of the three acts ZPNIP čl. 22 st. 2 names. Conduct:
  whether the person the rješenje decides on lodges an appeal against it.
* ZPIO čl. 136 is a permission to appeal ('može se podnijeti žalba'). Its own words exclude the razrez instead of a
  return (`scope`). The ZPNIP's exclusion of an appeal against the enforcement order, the statement of seizure and the
  decision on sale (čl. 22 st. 2) is a law 'koji se odnosi na indirektne poreze' providing otherwise: an `Exception`,
  sourced to ZPNIP čl. 22 st. 2.
* Reading: ZPIO čl. 136 reaches decisions in enforced collection through ZPNIP čl. 22 st. 1, the ZPNIP's specific rule on
  the review of administrative acts ('Sankcije i pregled upravnih radnji'), which applies the ZPIO with only the ZPNIP's
  own limits and exceptions; st. 2 and st. 6 show the ZPNIP lists the acts it removes from appeal, and the decision on a
  third-party claim is not among them. ZPNIP čl. 2 st. 3 ('kada se smatra potrebnim i saglasno ovom zakonu') concerns
  ZPIO principles and solutions in general and is itself subject to čl. 22; it is not read as letting the UIO decide by
  bylaw which ZPIO remedies apply. Under the opposite reading the law's permission would not reach the witness and there
  would be no collision; the finding states this doubt.
* Rulebook čl. 40 st. 2 (with čl. 6 st. 2) is a prohibition of the appeal ('nije dozvoljena žalba'): a duty not to
  lodge one. The civil action it names instead is not modelled; it does not make the appeal lawful.
* The third party is the person the rješenje decides on (its own claim), so it is a person ZPIO čl. 136 lets appeal; the
  article names no restriction to the tax debtor.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0511

open BihLaw

/-- A decision of the UIO. -/
structure Decision where
  /-- A first-instance rješenje of the UIO, or an act affecting a person's legal status (ZPIO čl. 136). -/
  firstInstanceUio : Bool
  /-- It is a razrez made in place of an indirect-tax return not filed in time (ZPIO čl. 136, 'izuzev razreza …'). -/
  assessmentInsteadOfReturn : Bool
  /-- It was made in the enforced collection of indirect taxes (ZPNIP čl. 22 st. 1; rulebook čl. 1). -/
  enforcement : Bool
  /-- It decides a third party's claim against a seizure (ZPNIP čl. 8 st. 1; rulebook čl. 39, 40 st. 1). -/
  thirdPartyClaim : Bool
  /-- It is an enforcement order, a written statement of seizure or a decision on sale (ZPNIP čl. 22 st. 2). -/
  listedEnforcementAct : Bool
  deriving Repr

/-- What the person the decision concerns does. -/
structure Conduct where
  /-- They lodge an appeal against the decision. -/
  appeals : Bool
  deriving DecidableEq, Repr

def zpioSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

def zpnipSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 89/05, 62/11", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- ZPNIP čl. 22 st. 2: "Protiv naloga za prinudnu naplatu, pisane izjave o zapljeni i odluke o prodaji ne može se
uložiti žalba." (a law on indirect taxes providing otherwise, ZPIO čl. 136 in fine). -/
def listedActs : Exception Decision :=
  { source := zpnipSrc "čl. 22 st. 2", holds := fun d => d.listedEnforcementAct = true }

/-- ZPIO čl. 136: "Protiv svakog prvostepenog rješenja koje donese UIO ili radnji koje utiču na pravni status lica,
izuzev razreza koji su sačinjeni umjesto poreznih prijava indirektnih poreza koje nisu dostavljene u zakonom ostavljenom
roku, može se podnijeti žalba u roku od 15 dana od dana uručenja rješenja, osim ako ovim ili bilo kojim drugim zakonom
koji se odnosi na indirektne poreze nije drugačije propisano.", in enforcement by ZPNIP čl. 22 st. 1 ("Zakon o postupku
indirektnog oporezivanja primjenjuje se kod sankcija i upravnih radnji, s ograničenjima i izuzecima koji su propisani
ovim zakonom.").

Conditions encoded: a first-instance rješenje of the UIO that is not a razrez instead of a return. Exception: the acts
of ZPNIP čl. 22 st. 2. Allowed: an appeal. -/
def appealAllowed : Norm Decision Conduct :=
  { source := zpioSrc "čl. 136"
    scope := fun d => d.firstInstanceUio = true ∧ d.assessmentInsteadOfReturn = false
    exceptions := [listedActs]
    deontic := .permission fun _ c => c.appeals = true }

/-- Rulebook čl. 40 st. 2: "Protiv rješenja iz stava (1) ovog člana nije dozvoljena žalba, ali se može pokrenuti
parnični postupak pred Sudom Bosne i Hercegovine.", with st. 1 ("Odluku o zahtjevu za potraživanje prava treće strane
donosi šef grupe za prinudnu naplatu u formi rješenja …") and čl. 6 st. 2.

Conditions encoded: a first-instance rješenje of the UIO in enforced collection deciding a third party's claim.
Compliant: no appeal is lodged. -/
def noAppeal : Norm Decision Conduct :=
  { source := rulebookSrc "čl. 40 st. 2"
    scope := fun d => d.firstInstanceUio = true ∧ d.enforcement = true ∧ d.thirdPartyClaim = true
    deontic := .duty fun _ c => c.appeals = false }

/-- Witness: the rješenje of the head of a Grupa za prinudnu naplatu rejecting a leasing company's ownership claim. -/
def witness : Decision :=
  { firstInstanceUio := true, assessmentInsteadOfReturn := false, enforcement := true, thirdPartyClaim := true,
    listedEnforcementAct := false }

theorem appeal_applies_of (d : Decision) (hf : d.firstInstanceUio = true) (ha : d.assessmentInsteadOfReturn = false)
    (hl : d.listedEnforcementAct = false) : appealAllowed.applies d := by
  refine ⟨⟨hf, ha⟩, ?_⟩
  intro e he
  simp only [appealAllowed, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  change d.listedEnforcementAct = true at h
  rw [hl] at h
  exact Bool.noConfusion h

theorem collide : Collide noAppeal appealAllowed witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, appeal_applies_of witness rfl rfl rfl,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: in 2026 the UIO, collecting a company's unpaid excise by enforcement, seizes a machine at the
company's premises. A leasing company claims to own the machine (ZPNIP čl. 8 st. 1, rulebook čl. 39). The head of the
Grupa za prinudnu naplatu rejects the claim by rješenje (rulebook čl. 40 st. 1). The leasing company wants to appeal
within 15 days. Under ZPIO čl. 136, applied in enforcement by ZPNIP čl. 22 st. 1, it may: the rješenje is a
first-instance rješenje of the UIO, not a razrez instead of a return, and not one of the three acts ZPNIP čl. 22 st. 2
removes from appeal. Under rulebook čl. 40 st. 2 (and čl. 6 st. 2) no appeal is allowed, only a civil action. The
rulebook forbids what the law allows. It is a bylaw of the state level and neither text yields, so no reconciling rule
decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict noAppeal appealAllowed :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: the two rules collide exactly for a first-instance rješenje in enforcement on a third party's claim that
is neither a razrez instead of a return nor one of the acts of ZPNIP čl. 22 st. 2. -/
theorem collide_iff (d : Decision) :
    Collide noAppeal appealAllowed d ↔
      d.firstInstanceUio = true ∧ d.enforcement = true ∧ d.thirdPartyClaim = true ∧
        d.assessmentInsteadOfReturn = false ∧ d.listedEnforcementAct = false := by
  constructor
  · intro ⟨⟨⟨hf, he, ht⟩, _⟩, ⟨⟨_, ha⟩, hex⟩, _⟩
    refine ⟨hf, he, ht, ha, ?_⟩
    cases h : d.listedEnforcementAct
    · rfl
    · exact absurd h (hex listedActs (by simp [appealAllowed]))
  · intro ⟨hf, he, ht, ha, hl⟩
    exact ⟨Norm.applies_of_no_exceptions rfl ⟨hf, he, ht⟩, appeal_applies_of d hf ha hl,
      ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- Control: a decision that does not decide a third-party claim (an enforcement rješenje on an objection, ZPNIP čl. 22
st. 6) is not under rulebook čl. 40 st. 2; nothing collides. -/
theorem no_collision_other_decision (d : Decision) (h : d.thirdPartyClaim = false) :
    ¬ Collide noAppeal appealAllowed d := by
  intro hc
  have := ((collide_iff d).1 hc).2.2.1
  rw [h] at this
  exact Bool.noConfusion this

/-- Control: against the acts ZPNIP čl. 22 st. 2 names the law itself excludes the appeal; nothing collides. -/
theorem no_collision_listed_act (d : Decision) (h : d.listedEnforcementAct = true) :
    ¬ Collide noAppeal appealAllowed d :=
  not_collide_of_defeated_right ⟨listedActs, by simp [appealAllowed], h⟩

end BihLaw.Findings.Bih0511
