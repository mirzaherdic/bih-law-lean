import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0184: health care abroad on an official trip, in schooling or on a private stay only for persons found free of diseases needing longer or permanent treatment (rulebook 106/23 čl. 21 st. 1, 7) vs the right to care that cannot wait, with no health condition (ZZO čl. 58 st. 1 tač. 3, čl. 59 st. 1)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26; not an
official consolidated text, the corpus's consolidation; čl. 3, 57–61 unchanged since 93/22) and the Правилник о
поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству
(Službeni glasnik Republike Srpske 106/23, no amendment found), adopted by the Minister under ZZO čl. 57 st. 4.
The treaty clause of čl. 59 st. 1 is read against the Sporazum između Bosne i Hercegovine i Savezne Republike
Jugoslavije o socijalnom osiguranju (Službeni glasnik BiH – Međunarodni ugovori 16/03; applied between BiH and
Serbia). Formalized in MH-448.

The law. 'Korišćenje zdravstvene zaštite za vrijeme boravka u inostranstvu iz sredstava obaveznog zdravstvenog
osiguranja podrazumijeva zdravstvenu zaštitu koja se pruža osiguranom licu za vrijeme boravka u državama sa kojima
je BiH zaključila ili preuzela međunarodne ugovore' (čl. 57 st. 1). 'Pravo na zdravstvenu zaštitu za vrijeme boravka
u inostranstvu ima osiguranik koji je: … 3) na službenom putu, 4) na redovnom školovanju u inostranstvu, …' (čl. 58
st. 1). 'Osiguranik iz člana 58. stav 1. t. 1) do 4) ovog zakona ima pravo na korišćenje zdravstvene zaštite u
inostranstvu koja se ne može odgoditi do njegovog povratka u Republiku, ako međunarodnim ugovorom nije drugačije
određeno' (čl. 59 st. 1). The one further condition the law sets is notice to the Fund (čl. 60 st. 1, 3). Rights
'ostvaruju se i koriste u sadržaju, obimu i na način uređen ovim zakonom' (čl. 3 st. 2).

The treaty with Serbia. 'Lice koje ispunjava uslove za pravo na davanje u naturi prema pravnim propisima jedne
države ugovornice ima pravo na zdravstvenu zaštitu od strane nosioca … boravišta, … pod uslovom da: … 3. njegovo
stanje za vrijeme boravka u drugoj državi ugovornici zahtjeva hitno pružanje zdravstvene zaštite, a lice nije otišlo
u tu državu ugovornicu u cilju liječenja' (čl. 11 st. 1). It bars only travelling for treatment, not illness at
departure.

The rulebook čl. 21 st. 1: 'Осигурана лица на службеном путу, на редовном школовању и на привременом боравку ради
приватног посла у иностранству остварују здравствену заштиту у иностранству уколико им је прије њиховог одласка у
иностранство утврђено да не болују од акутних или хроничних болести за које је потребно дуже или стално лијечење,
односно да се не налазе у стању које би убрзо по доласку у иностранство захтијевало дуже лијечење, односно смјештај
у стационарну здравствену установу, те им је на основу тога издат Инообразац.' St. 7: 'Уколико је на обрасцу из
става 2. овог члана здравствено стање осигураног лица оцијењено као нестабилно (не препоручује се путовање), на
основу захтјева осигураног лица Фонд не издаје Инообразац.'

Modelling choices.
* Situation: an insured person's stay abroad: the ground of the stay (ZZO čl. 58 st. 1), the state (Serbia, another
  treaty state, a state with no treaty), whether the care needed cannot wait until return and is urgent, whether
  the person went there for treatment, whether the Fund was notified, whether before departure the person was found
  free of the diseases and states the rulebook names, and whether the Inoobrazac was issued.
* Conduct: whether the Fund bears the cost of the care from compulsory insurance.
* The law norm is čl. 58 st. 1 tač. 1–4 with čl. 59 st. 1 and čl. 57 st. 1 (a treaty state). Its exceptions: the
  treaty clause of čl. 59 st. 1, and čl. 60 st. 3 (no notice). The treaty clause is written conservatively: for
  Serbia it holds where the treaty's own conditions fail (the person went for treatment, or the care is not urgent:
  'hitno' may be narrower than 'ne može se odgoditi'); for any other treaty state, whose treaty is not in corpus, it
  is taken to hold always. čl. 60 st. 3's counter-exception (justified health reasons for not notifying) is left
  out. Each choice only narrows the law norm.
* The rulebook norm is read a contrario from st. 1 ('остварују … уколико …, те им је на основу тога издат
  Инообразац'), with st. 7: where the person was not found free of those diseases and states, or no Inoobrazac was
  issued on that basis, the care abroad is not exercised at the expense of insurance. It is written as a permission
  for the Fund not to bear the cost; st. 7's refusal is stronger, so the collision holds a fortiori.
* No priority clause: the law does not leave the conditions of the right to the rulebook (čl. 57 st. 5 delegates
  the 'način, sadržaj i obim'), and the rulebook names no derogation; its čl. 2 ('у складу са Законом') is a
  statement of the Fund's task, not a clause giving way, and is not encoded as one.
-/

namespace BihLaw.Findings.Bih0184

/-- The ground of the stay abroad (ZZO čl. 58 st. 1). -/
inductive Ground where
  /-- tač. 1: sent to work or training abroad by an employer seated in the Republic. -/
  | posted
  /-- tač. 2: working in a BiH diplomatic or consular mission. -/
  | diplomatic
  /-- tač. 3: 'na službenom putu'. -/
  | officialTrip
  /-- tač. 4: 'na redovnom školovanju u inostranstvu'. -/
  | schooling
  /-- tač. 5: 'na privremenom boravku u inostranstvu' (in the rulebook: 'ради приватног посла'). -/
  | temporaryStay
  deriving Repr, DecidableEq

/-- The state of the stay. -/
inductive Destination where
  | serbia
  /-- A state with which BiH has concluded or taken over a treaty, other than Serbia. -/
  | otherTreatyState
  | nonTreatyState
  deriving Repr, DecidableEq

/-- An insured person's stay abroad and the care needed during it. -/
structure Stay where
  ground : Ground
  destination : Destination
  /-- The care 'se ne može odgoditi do njegovog povratka u Republiku' (ZZO čl. 59 st. 1). -/
  cannotWait : Bool
  /-- The state 'zahtjeva hitno pružanje zdravstvene zaštite' (treaty čl. 11 st. 1 tač. 3). -/
  urgent : Bool
  /-- The person went to the state 'u cilju liječenja' (treaty čl. 11 st. 1 tač. 3). -/
  wentForTreatment : Bool
  /-- A temporary stay is 'ради приватног посла' (rulebook čl. 21 st. 1; added in the MH-450 cross-check). -/
  privateBusiness : Bool
  /-- The person notified the Fund without delay (ZZO čl. 60 st. 1). -/
  notifiedFund : Bool
  /-- Before departure the person was found not to suffer from the diseases and states of rulebook čl. 21 st. 1. -/
  foundFree : Bool
  /-- The Inoobrazac was issued (rulebook čl. 21 st. 1, 6, 7). -/
  formIssued : Bool
  deriving Repr

/-- Whether the Fund bears the cost of the care abroad from compulsory insurance. -/
inductive Cover where
  | fundBears
  | notBorne
  deriving Repr, DecidableEq

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству",
    gazette := "Službeni glasnik Republike Srpske 106/23", article }

/-- The grounds of ZZO čl. 58 st. 1 t. 1) do 4). -/
def groundOfSt1to4 : Ground → Bool
  | .posted | .diplomatic | .officialTrip | .schooling => true
  | .temporaryStay => false

/-- ZZO čl. 59 st. 1: '… ako međunarodnim ugovorom nije drugačije određeno.' Read against the treaty with Serbia
(Međunarodni ugovori 16/03, čl. 11 st. 1 tač. 3: '… njegovo stanje za vrijeme boravka u drugoj državi ugovornici
zahtjeva hitno pružanje zdravstvene zaštite, a lice nije otišlo u tu državu ugovornicu u cilju liječenja'): for
Serbia the treaty provides otherwise at most where its conditions fail; other treaties are not in corpus, so for
any other treaty state the clause is taken to hold. -/
def treatyOtherwise : Exception Stay :=
  { source := zzoSource "čl. 59 st. 1 (ako međunarodnim ugovorom nije drugačije određeno)"
    holds := fun s =>
      (s.destination = .serbia ∧ (s.wentForTreatment = true ∨ s.urgent = false)) ∨
        s.destination = .otherTreatyState }

/-- ZZO čl. 60 st. 3: 'Osigurano lice koje ne postupi u skladu sa stavom 1. ovog člana nema pravo na teret sredstava
obaveznog zdravstvenog osiguranja ostvariti zdravstvenu zaštitu u inostranstvu, osim u slučaju …' (the
counter-exception is left out, which only narrows the law norm). -/
def noNotice : Exception Stay :=
  { source := zzoSource "čl. 60 st. 3", holds := fun s => s.notifiedFund = false }

/-- ZZO čl. 59 st. 1: "Osiguranik iz člana 58. stav 1. t. 1) do 4) ovog zakona ima pravo na korišćenje zdravstvene
zaštite u inostranstvu koja se ne može odgoditi do njegovog povratka u Republiku, ako međunarodnim ugovorom nije
drugačije određeno.", with čl. 58 st. 1 ("Pravo na zdravstvenu zaštitu za vrijeme boravka u inostranstvu ima
osiguranik koji je: … 3) na službenom putu, 4) na redovnom školovanju u inostranstvu, …") and čl. 57 st. 1 (care
abroad from compulsory insurance is care 'za vrijeme boravka u državama sa kojima je BiH zaključila ili preuzela
međunarodne ugovore').

Conditions encoded: a ground of čl. 58 st. 1 tač. 1–4, a stay in a treaty state, care that cannot wait until return.
Exceptions: the treaty provides otherwise (`treatyOtherwise`), no notice (`noNotice`). Compliant: the Fund bears the
cost from compulsory insurance. -/
def lawRight : Norm Stay Cover :=
  { source := zzoSource "čl. 59 st. 1, čl. 58 st. 1 tač. 1–4, čl. 57 st. 1"
    scope := fun s => groundOfSt1to4 s.ground = true ∧ s.destination ≠ .nonTreatyState ∧ s.cannotWait = true
    exceptions := [treatyOtherwise, noNotice]
    deontic := .duty fun _ c => c = .fundBears }

/-- Rulebook čl. 21 st. 1 (a contrario): "Осигурана лица на службеном путу, на редовном школовању и на привременом
боравку ради приватног посла у иностранству остварују здравствену заштиту у иностранству уколико им је прије
њиховог одласка у иностранство утврђено да не болују од акутних или хроничних болести за које је потребно дуже или
стално лијечење, … те им је на основу тога издат Инообразац.", with st. 7 ("Уколико је на обрасцу из става 2.
овог члана здравствено стање осигураног лица оцијењено као нестабилно (не препоручује се путовање), на основу
захтјева осигураног лица Фонд не издаје Инообразац.").

Conditions encoded: an official trip, regular schooling or a temporary private stay, and the person was not found
free of those diseases and states, or no Inoobrazac was issued. Allows: the Fund does not bear the cost. -/
def rulebookNoCover : Norm Stay Cover :=
  { source := rulebookSource "čl. 21 st. 1 (a contrario), st. 7"
    scope := fun s => (s.ground = .officialTrip ∨ s.ground = .schooling ∨
        (s.ground = .temporaryStay ∧ s.privateBusiness = true)) ∧
      (s.foundFree = false ∨ s.formIssued = false)
    deontic := .permission fun _ c => c = .notBorne }

/-- Witness: an employee sent on a ten-day official trip to Serbia, still recovering from an acute illness that
needs longer treatment; the family doctor marks the form 'unstable' and the Fund issues no Inoobrazac. In Serbia the
employee falls, fractures a wrist and needs urgent care that cannot wait; the trip was not for treatment, and the
employee notifies the Fund at once. -/
def witness : Stay :=
  { ground := .officialTrip, destination := .serbia, cannotWait := true, urgent := true,
    wentForTreatment := false, privateBusiness := false, notifiedFund := true, foundFree := false,
    formIssued := false }

theorem collide : Collide rulebookNoCover lawRight witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inl rfl⟩, ?_, ?_⟩
  · refine ⟨⟨rfl, by decide, rfl⟩, ?_⟩
    intro e he
    simp only [lawRight, List.mem_cons, List.mem_nil_iff, or_false] at he
    rcases he with he | he <;> subst he <;> simp [treatyOtherwise, noNotice, witness]
  · exact ⟨.notBorne, rfl, fun h => Cover.noConfusion h⟩

/-- A person found free of those diseases and holding the Inoobrazac meets no collision: the rulebook then does not
withhold the care. -/
theorem no_collision_with_form (s : Stay) (hf : s.foundFree = true) (hi : s.formIssued = true) :
    ¬ Collide rulebookNoCover lawRight s := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  rcases h with h | h
  · rw [hf] at h; exact Bool.noConfusion h
  · rw [hi] at h; exact Bool.noConfusion h

/-- The witness in words: an employee on an official trip to Serbia, who before departure was found to be still ill
and got no Inoobrazac, needs urgent care that cannot wait. Under ZZO čl. 58 st. 1 tač. 3 and čl. 59 st. 1 the
employee has the right to that care at the expense of insurance: Serbia is a treaty state (čl. 57 st. 1), its treaty
grants urgent care to anyone who did not travel for treatment (čl. 11 st. 1 tač. 3), so it does not provide
otherwise, and the Fund was notified (čl. 60). Under rulebook čl. 21 st. 1 and 7 the care is not exercised at the
expense of insurance, as the person was not found free of disease and has no form. The Fund may refuse (rulebook)
what it must bear (law). The rulebook is a bylaw of the law; neither yields to the other, and specialis and
posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict rulebookNoCover lawRight :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (s : Stay) (ha : lawRight.applies s) (hb : rulebookNoCover.applies s) :
    Prevails lawRight rulebookNoCover s :=
  (superior_beats_posterior (a := lawRight) (b := rulebookNoCover) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0184
