import BihLaw.Defeasible

/-!
# BIH-2916, cross-check (MH-2737): an illegal weapon handed in voluntarily in Bosansko-podrinjski kanton

Second formalization, made from the claim and the articles alone (`docs/method/cross-check.md`).

* Bosansko-podrinjski kanton, Закон о набављању, држању и ношењу оружја и муниције čl. 84 (text of 16/23) st. 1: 'Osoba koja
  posjeduje ili pronađe oružje, … čije je nabavljanje, držanje i nošenje ovim Zakonom zabranjeno ili je za isto potrebno
  odobrenje za nabavku, obvezno je isto bez odgađanja prijaviti najbližoj policijskoj stanici radi njegove predaje'; st. 2:
  'Osoba koja najkasnije do 1. 1. 2025. godine postupi sukladno stavku (1) ovog članka, a prije poduzimanja policijskih
  istražnih radnji ili prije započinjanja istrage krivičnog djela ili primjene drugih policijskih ovlaštenja, protiv te
  osobe se neće pokretati prekršajni niti krivični postupak.'
* FBiH Zakon o krivičnom postupku čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno
  krivično djelo, osim ako zakonom nije drugačije propisano.'
* FBiH Krivični zakon čl. 122 st. 2: 'Amnestiju za krivična djela propisana ovim i drugim zakonom Federacije može dati
  Parlament Federacije, a za krivična djela propisana zakonom kantona skupština kantona'; čl. 122 st. 1: amnesty gives
  'oslobođenje od krivičnog gonjenja'; čl. 371 st. 1 and 3 ('Ko dobrovoljno preda sredstva … može se blaže kazniti').
-/

namespace BihLaw.Findings.Bih2916CrossCheck

/-- Whose law lays the offence down. -/
inductive Propis where
  | krivicniZakonFBiH | zakonKantona
  deriving DecidableEq, Repr

/-- An offence of unlawful possession of a weapon, and what its holder did with the weapon in the canton. -/
structure Slucaj where
  /-- The offence whose prosecution is in question. -/
  djeloPropisuje : Propis
  posjedujeIliPronadje : Bool
  /-- Acquiring and holding the weapon is banned by the cantonal law or needs an approval. -/
  zabranjenoIliTrebaOdobrenje : Bool
  /-- Reported 'bez odgađanja' to the nearest police station for hand-in. -/
  prijavioBezOdgadjanja : Bool
  /-- Day of the report, `YYYYMMDD`. -/
  danPrijave : Nat
  /-- Before any police inquiry, investigation or use of other police powers. -/
  prijePolicijskihRadnji : Bool
  /-- The Parliament of the Federation has given an amnesty that covers the offence. -/
  amnestijaParlamenta : Bool
  /-- A federal law bars prosecution on another ground (limitation, immunity, final judgment …). -/
  drugaFederalnaSmetnja : Bool

inductive Postupanje where
  | pokrenutiGonjenje | nePokrenuti
  deriving DecidableEq, Repr

/-- Čl. 84 st. 2 with the conditions of st. 1 it refers to. It does not ask whose law lays the offence down. -/
def uvjetiPredaje (s : Slucaj) : Prop :=
  s.posjedujeIliPronadje = true ∧ s.zabranjenoIliTrebaOdobrenje = true ∧ s.prijavioBezOdgadjanja = true ∧
    s.danPrijave ≤ 20250101 ∧ s.prijePolicijskihRadnji = true

/-- 'protiv te osobe se neće pokretati prekršajni niti krivični postupak'. -/
def kanton : Norm Slucaj Postupanje :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
                act := "Закон о набављању, држању и ношењу оружја и муниције"
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23"
                article := "čl. 84 st. 2, st. 1" }
    scope := uvjetiPredaje
    deontic := .duty fun _ c => c = .nePokrenuti }

def izvorZKP : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := "čl. 18" }

def izvorKZ122 : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := "čl. 122 st. 2" }

/-- 'osim ako zakonom nije drugačije propisano' (ZKP čl. 18), read with KZ čl. 122 st. 2: freeing from prosecution belongs
to the Parliament for the code's offences and to the canton's assembly for offences of the canton's own laws. That a
cantonal law is no such 'zakon' for an offence of the code is an inference from čl. 122 st. 2; the other reading is
`rijeseno_ako_vazi_svaki_zakon`. -/
def amnestijaFBiH : Exception Slucaj :=
  { source := izvorKZ122
    holds := fun s => s.djeloPropisuje = .krivicniZakonFBiH ∧ s.amnestijaParlamenta = true }
def amnestijaKantona : Exception Slucaj :=
  { source := izvorKZ122
    holds := fun s => s.djeloPropisuje = .zakonKantona ∧ uvjetiPredaje s }
def drugaSmetnja : Exception Slucaj :=
  { source := izvorZKP, holds := fun s => s.drugaFederalnaSmetnja = true }

/-- Whether there is evidence is weighed in each case. Written as an open term after the comparison with the first module
(MH-2737): the blind version had a `Bool` here, which hid that a body decides it. -/
def dokazi : OpenTerm Slucaj :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := izvorZKP
    decidedBy := "the prosecutor, then the court that decides on the indictment"
    why := "whether what was gathered shows an offence is weighed in each case" }

/-- ZKP čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi'. Hand-in is no exception: for it KZ
čl. 371 st. 3 only allows a milder sentence, which presupposes a prosecution. -/
def zkp : Norm Slucaj Postupanje :=
  { source := izvorZKP, enacted := 20030801
    scope := fun s => dokazi.Holds s
    exceptions := [amnestijaFBiH, amnestijaKantona, drugaSmetnja]
    deontic := .duty fun _ c => c = .pokrenutiGonjenje }

/-- On 1 December 2024 a person in Goražde who bought an automatic rifle without authority the day before (KZ čl. 371 st. 1)
reports it to the police of their own accord, before any inquiry. No amnesty of the Parliament and no other bar. -/
def predaja : Slucaj :=
  { djeloPropisuje := .krivicniZakonFBiH, posjedujeIliPronadje := true
    zabranjenoIliTrebaOdobrenje := true, prijavioBezOdgadjanja := true, danPrijave := 20241201
    prijePolicijskihRadnji := true, amnestijaParlamenta := false, drugaFederalnaSmetnja := false }

/-- **The conflict.** For the offence of KZ čl. 371 st. 1 the cantonal law says no criminal proceedings are started against
the person who handed the rifle in; ZKP čl. 18 obliges the prosecutor to prosecute, and nobody competent under KZ čl. 122
st. 2 has freed them. That there is evidence of the offence is the hypothesis. Two legal orders, so nothing settles the pair. -/
theorem conflict (h : Determined [dokazi] predaja) : GenuineConflict kanton zkp := by
  refine ⟨predaja, ⟨Norm.applies_of_no_exceptions rfl (by simp [kanton, uvjetiPredaje, predaja]),
    ⟨h _ (List.mem_singleton.2 rfl), ?_⟩, ?_⟩,
    unsettled_of_order_ne (by simp [kanton, zkp, izvorZKP]) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [zkp, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> simp [amnestijaFBiH, amnestijaKantona, drugaSmetnja, predaja]
  · intro c ⟨h1, h2⟩
    have h1 : c = .nePokrenuti := h1
    have h2 : c = .pokrenutiGonjenje := h2
    rw [h1] at h2
    cases h2

/-- Control: for an offence of the canton's own law (čl. 73) the assembly may free from prosecution; nothing collides. -/
theorem bez_sukoba_za_djelo_kantona (s : Slucaj) (h : s.djeloPropisuje = .zakonKantona) :
    ¬ GenuineConflictAt kanton zkp s := by
  intro ⟨⟨ha, hb, _⟩, _⟩
  exact hb.2 amnestijaKantona (by simp [zkp]) ⟨h, ha.1⟩

/-- ZKP čl. 18 if any law, a cantonal one too, could free from prosecuting the code's offences. -/
def zkpSvakiZakon : Norm Slucaj Postupanje :=
  { zkp with yields := fun src => src.rank = .law }

/-- Control: on that reading the clause of čl. 18 settles the pair for the canton. -/
theorem rijeseno_ako_vazi_svaki_zakon : Settled kanton zkpSvakiZakon := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, kanton, zkpSvakiZakon, zkp, izvorZKP])
  | posterior => exact absurd h.1 (by simp [SameOrder, kanton, zkpSvakiZakon, zkp, izvorZKP])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by simp [zkpSvakiZakon, zkp, izvorZKP])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2916CrossCheck
