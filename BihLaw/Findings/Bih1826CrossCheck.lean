import BihLaw.Defeasible

/-!
# BIH-1826, cross-check (MH-1691)

Which candidates of a party's list get the seats the list has won in the Assembly of Hercegovačko-neretvanski
kanton, at the election (`conflict`) and when a seat falls vacant (`conflict_replacement`).
Written from the articles alone, before the first formalization and its twin were opened.

**The words 'prema broju dobivenih glasova'** in čl. 26 st. 2 can be read in two ways:
1. the votes of the party: they decide how many seats the list gets, and the seats go down the list from its top;
2. the votes of each candidate: the 'top' is made of those with most votes.
The first is the claim's reading, and st. 3 ('koje slijede sa ostatka vrha liste') fits it. The witness of
`conflict` is chosen so that the law collides with the article on **both** (`conflict_by_candidate_votes`): below
20 % the law goes by the list, whatever the votes; above it by the votes, whatever the list.

Outside the norms, but read for them:
* Ustav HNK čl. 25: members are elected "na demokratskim i neposrednim izborima, tajnim glasanjem … u skladu sa
  Ustavom i Zakonom". It asks for both the constitution and the law; it does not make čl. 26 give way to the law.
* Izborni zakon BiH čl. 1.1 ("principi koji važe za izbore na svim nivoima vlasti") and 13.1 (cantonal seats
  "u skladu s odredbom člana 13.5"): the law governs this assembly. It has no clause giving way to a cantonal
  constitution on this point.
* Izborni zakon BiH čl. 5.14 st. 2: a voter may mark up to three candidates of one list, so candidates have votes
  of their own, and some may have few.
* Ustav Federacije BiH čl. V.5 st. 4 says the same as čl. 26: `conflict_federal`.
* Ustav BiH čl. III st. 3 b) binds the entities' units to the 'odluka institucija Bosne i Hercegovine'. Whether a
  law is meant is not needed here, so no `outranks` is set: the pair is unsettled either way.
-/

namespace BihLaw.Findings.Bih1826CrossCheck

/-- The body the seats are in. -/
inductive Organ where
  | skupstinaHnk
  | skupstinaDrugogKantona
  | opcinskoVijece
  deriving DecidableEq

/-- Whose list it is. The cantonal article speaks of a 'registrirana stranka', the law of any list. -/
inductive Podnosilac where
  | stranka
  | koalicija
  | nezavisniKandidati
  deriving DecidableEq

/-- Seats filled after the election, or a seat that fell vacant. -/
inductive Prilika where
  | izbor
  /-- `clan110`: the mandate ended 'u skladu sa članom 1.10' of the law (resignation, death, …). -/
  | zamjena (clan110 : Bool)
  deriving DecidableEq

/-- One list and the seats to give to its candidates. Candidates are numbered from 0 in the order of the list;
those numbers below `glasovi.length` are on it. The seats are those the list has won, no more than it has
candidates left (čl. 13.5 st. 2 of the law deals with a list that runs out). -/
structure Lista where
  organ : Organ
  podnosilac : Podnosilac
  prilika : Prilika
  /-- 'Ukupan broj važećih glasova koje je ta lista dobila'. -/
  glasovi_liste : Nat
  /-- The votes of each candidate, in the order of the list. -/
  glasovi : List Nat
  /-- Candidates who already have or had a seat of the list. -/
  vec_biran : List Nat
  /-- Seats to fill. -/
  mandati : Nat

namespace Lista

/-- Votes of candidate `i`. -/
def glas (l : Lista) (i : Nat) : Nat := l.glasovi.getD i 0

/-- 'Najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista dobila'. -/
def Prag (l : Lista) (i : Nat) : Prop := l.glasovi_liste ≤ 5 * l.glas i

/-- On the list and not yet seated. -/
def Slobodan (l : Lista) (i : Nat) : Prop := i < l.glasovi.length ∧ i ∉ l.vec_biran

end Lista

/-- Who gets a seat. -/
abbrev Dodjela := Nat → Bool

/-- `d` gives exactly the seats to fill, to free candidates of the list, and passes over nobody who comes
strictly first: whoever gets a seat stands `prije` whoever is left without. -/
def PoRedu (l : Lista) (prije : Nat → Nat → Prop) (d : Dodjela) : Prop :=
  (∀ i, d i = true → l.Slobodan i) ∧
  ((List.range l.glasovi.length).filter d).length = l.mandati ∧
  ∀ i j, d i = true → l.Slobodan j → d j = false → prije i j

/-- The order of the list. -/
def redListe (i j : Nat) : Prop := i < j

/-- The order of čl. 13.5 st. 4: those with 20 % first, by votes; then the others by their place on the list. -/
def redZakona (l : Lista) (i j : Nat) : Prop :=
  (l.Prag i ∧ l.Prag j ∧ l.glas j ≤ l.glas i) ∨ (l.Prag i ∧ ¬ l.Prag j) ∨ (¬ l.Prag i ∧ ¬ l.Prag j ∧ i < j)

def ustavHnk2 : Source where
  jurisdiction := .canton "Hercegovačko-neretvanski"
  rank := .constitution
  act := "Ustav Hercegovačko-neretvanskog kantona"
  gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
  article := "čl. 26 st. 2"

def ustavHnk3 : Source where
  jurisdiction := .canton "Hercegovačko-neretvanski"
  rank := .constitution
  act := "Ustav Hercegovačko-neretvanskog kantona"
  gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
  article := "čl. 26 st. 3"

def ustavFbih : Source where
  jurisdiction := .fbih
  rank := .constitution
  act := "Ustav Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
  article := "čl. V.5 st. 4"

def zakon135 : Source where
  jurisdiction := .state
  rank := .law
  act := "Izborni zakon Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
  article := "čl. 13.5 st. 4"

def zakon136 : Source where
  jurisdiction := .state
  rank := .law
  act := "Izborni zakon Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
  article := "čl. 13.6 st. 1"

/-- Ustav HNK čl. 26 st. 1 and 2: "Prije svakih izbora, svaka registrirana stranka koja sudjeluje na izborima
objavljuje izbornu listu kandidata. Poslanici u Skupštini Kantona bit će birani sa vrha liste te stranke prema
broju dobivenih glasova."
Conditions: the Assembly of this canton, the list of a registered party, the election. -/
def vrhListe : Norm Lista Dodjela where
  source := ustavHnk2
  scope l := l.organ = .skupstinaHnk ∧ l.podnosilac = .stranka ∧ l.prilika = .izbor
  deontic := .duty fun l d => PoRedu l redListe d

/-- The same article on the second reading of 'prema broju dobivenih glasova': by the candidates' own votes. -/
def vrhPoGlasovima : Norm Lista Dodjela :=
  { vrhListe with deontic := .duty fun l d => PoRedu l (fun i j => l.glas j ≤ l.glas i) d }

/-- Ustav HNK čl. 26 st. 3: "Zamjene za poslanike vrše se od osoba koje slijede sa ostatka vrha liste."
Conditions: the Assembly of this canton, a member elected from a party's list, a seat fallen vacant for whatever
reason. -/
def ostatakListe : Norm Lista Dodjela where
  source := ustavHnk3
  scope l := l.organ = .skupstinaHnk ∧ l.podnosilac = .stranka ∧ ∃ b, l.prilika = .zamjena b
  deontic := .duty fun l d => PoRedu l redListe d

/-- Ustav Federacije BiH čl. V.5 st. 4: "Kantonalni poslanici bit će birani sa vrha liste te stranke prema broju
dobivenih glasova." The same rule for every canton. -/
def vrhListeFbih : Norm Lista Dodjela where
  source := ustavFbih
  scope l := (l.organ = .skupstinaHnk ∨ l.organ = .skupstinaDrugogKantona) ∧ l.podnosilac = .stranka ∧
    l.prilika = .izbor
  deontic := .duty fun l d => PoRedu l redListe d

/-- Izborni zakon BiH čl. 13.5 st. 4: "Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se
najprije među kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja
važećih glasova koje je ta lista dobila, i to dodjelom mandata prema redoslijedu od najvećeg do najmanjeg broja
glasova. Ako je pri tome ostalo još mandata …, raspodjela mandata među preostalim kandidatima sa liste vrši se
prema njihovom redoslijedu na listi."
Conditions: any cantonal assembly, seats won by a list, whoever submitted it, the election. -/
def dvadesetPosto : Norm Lista Dodjela where
  source := zakon135
  scope l := (l.organ = .skupstinaHnk ∨ l.organ = .skupstinaDrugogKantona) ∧ l.prilika = .izbor
  deontic := .duty fun l d => PoRedu l (redZakona l) d

/-- Izborni zakon BiH čl. 13.6 st. 1: "Ako mandat kandidata sa liste političke stranke, koalicije, ili nezavisnih
kandidata prestane u skladu sa članom 1.10 ovog zakona, mandat se dodjeljuje sljedećem kandidatu, u skladu sa
članom 13.5 stav (4) ovog zakona."
Conditions: a seat won by a list, the mandate ended under čl. 1.10. St. 4 of čl. 13.5 is the rule for cantonal
assemblies, so the municipal councils are left out. -/
def sljedeciKandidat : Norm Lista Dodjela where
  source := zakon136
  scope l := (l.organ = .skupstinaHnk ∨ l.organ = .skupstinaDrugogKantona) ∧ l.prilika = .zamjena true
  deontic := .duty fun l d => PoRedu l (redZakona l) d

/-- A party's list with 100 votes and two seats in the Assembly. Its first candidate has 5 votes, the second 10,
the third 30. -/
def izbori : Lista where
  organ := .skupstinaHnk
  podnosilac := .stranka
  prilika := .izbor
  glasovi_liste := 100
  glasovi := [5, 10, 30]
  vec_biran := []
  mandati := 2

/-- A party's list with 100 votes and one seat. The third candidate had it (30 votes) and resigned. Of the
others the first has 5 votes, the second 10, the fourth 25. -/
def ostavka : Lista where
  organ := .skupstinaHnk
  podnosilac := .stranka
  prilika := .zamjena true
  glasovi_liste := 100
  glasovi := [5, 10, 30, 25]
  vec_biran := [2]
  mandati := 1

/-- By the law the seats of `izbori` go to the third and the first candidate, and to nobody else. -/
theorem zakon_izbori {d : Dodjela} (h : PoRedu izbori (redZakona izbori) d) :
    d 0 = true ∧ d 1 = false ∧ d 2 = true := by
  obtain ⟨_, hn, hr⟩ := h
  have h02 := hr 0 2
  have h12 := hr 1 2
  have h10 := hr 1 0
  revert hn h02 h12 h10
  cases h0 : d 0 <;> cases h1 : d 1 <;> cases h2 : d 2 <;>
    simp [izbori, redZakona, Lista.Slobodan, Lista.Prag, Lista.glas, List.range, List.range.loop,
      List.filter, h0, h1, h2]

/-- The law can be complied with there. -/
theorem zakon_izbori_moguc : PoRedu izbori (redZakona izbori) (fun i => i == 0 || i == 2) := by
  refine ⟨?_, by decide, ?_⟩
  · intro i hi
    simp at hi
    rcases hi with rfl | rfl <;> simp [Lista.Slobodan, izbori]
  · intro i j hi hj hd
    simp at hi hd
    have hj' : j < 3 := hj.1
    have : j = 1 := by omega
    subst this
    rcases hi with rfl | rfl <;> simp [redZakona, Lista.Prag, Lista.glas, izbori]

theorem unsettled_izbor : ¬ Settled vrhListe dvadesetPosto ∧ ¬ Settled dvadesetPosto vrhListe :=
  unsettled_of_order_ne (by simp [vrhListe, dvadesetPosto, ustavHnk2, zakon135]) (fun h => h) (fun h => h)

/-- **The conflict.** Witness: `izbori`. By the cantonal constitution the first two candidates of the list are
elected. By the law the third is elected first (30 % of the list's votes), then the first of the list; the second
is not. -/
theorem conflict : GenuineConflict vrhListe dvadesetPosto := by
  refine ⟨izbori, ⟨⟨⟨rfl, rfl, rfl⟩, by simp [vrhListe]⟩, ⟨⟨Or.inl rfl, rfl⟩, by simp [dvadesetPosto]⟩, ?_⟩,
    unsettled_izbor⟩
  rintro d ⟨⟨_, _, hr⟩, hz⟩
  obtain ⟨_, h1, h2⟩ := zakon_izbori hz
  have := hr 2 1 h2 (by simp [Lista.Slobodan, izbori]) h1
  simp [redListe] at this

/-- **Control.** The same witness collides on the other reading of 'prema broju dobivenih glasova': by votes the
third and the second candidate would be elected, by the law the third and the first. -/
theorem conflict_by_candidate_votes : GenuineConflict vrhPoGlasovima dvadesetPosto := by
  refine ⟨izbori, ⟨⟨⟨rfl, rfl, rfl⟩, by simp [vrhPoGlasovima, vrhListe]⟩,
    ⟨⟨Or.inl rfl, rfl⟩, by simp [dvadesetPosto]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [vrhPoGlasovima, vrhListe, dvadesetPosto, ustavHnk2, zakon135])
      (fun h => h) (fun h => h)⟩
  rintro d ⟨⟨_, _, hr⟩, hz⟩
  obtain ⟨h0, h1, _⟩ := zakon_izbori hz
  have := hr 0 1 h0 (by simp [Lista.Slobodan, izbori]) h1
  simp [Lista.glas, izbori] at this

/-- The federal constitution's rule for the cantons collides with the law in the same way. -/
theorem conflict_federal : GenuineConflict vrhListeFbih dvadesetPosto := by
  refine ⟨izbori, ⟨⟨⟨Or.inl rfl, rfl, rfl⟩, by simp [vrhListeFbih]⟩,
    ⟨⟨Or.inl rfl, rfl⟩, by simp [dvadesetPosto]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [vrhListeFbih, dvadesetPosto, ustavFbih, zakon135])
      (fun h => h) (fun h => h)⟩
  rintro d ⟨⟨_, _, hr⟩, hz⟩
  obtain ⟨_, h1, h2⟩ := zakon_izbori hz
  have := hr 2 1 h2 (by simp [Lista.Slobodan, izbori]) h1
  simp [redListe] at this

/-- **The replacement.** Witness: `ostavka`. By the cantonal constitution the first candidate of the rest of the
list follows; by the law the fourth, the only one left with 20 % of the list's votes. -/
theorem conflict_replacement : GenuineConflict ostatakListe sljedeciKandidat := by
  refine ⟨ostavka, ⟨⟨⟨rfl, rfl, true, rfl⟩, by simp [ostatakListe]⟩,
    ⟨⟨Or.inl rfl, rfl⟩, by simp [sljedeciKandidat]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [ostatakListe, sljedeciKandidat, ustavHnk3, zakon136])
      (fun h => h) (fun h => h)⟩
  rintro d ⟨⟨hs, hn, hr⟩, ⟨_, _, hz⟩⟩
  have h2 : d 2 = false := by
    cases h : d 2 with
    | false => rfl
    | true => exact absurd (hs 2 h).2 (by simp [ostavka])
  have a03 := hz 0 3
  have a13 := hz 1 3
  have b30 := hr 3 0
  revert hn a03 a13 b30
  cases h0 : d 0 <;> cases h1 : d 1 <;> cases h3 : d 3 <;>
    simp [ostavka, redZakona, redListe, Lista.Slobodan, Lista.Prag, Lista.glas, List.range, List.range.loop,
      List.filter, h0, h1, h2, h3]

end BihLaw.Findings.Bih1826CrossCheck
