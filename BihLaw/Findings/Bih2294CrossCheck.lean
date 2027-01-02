import BihLaw.Defeasible

/-!
# BIH-2294, cross-check (MH-2879)

Second formalization, written from the claim and the articles in `corpus/` before the first module was opened
(`docs/method/cross-check.md`). Acts: Zakon o lokalnoj samoupravi (Službene novine Kantona
Sarajevo 22/00 – prečišćeni tekst (19/97, 14/00)), čl. 28, 29 item 5, 33, 54, and the Constitution of the canton, čl. 37;
Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine (Službene novine
Federacije BiH 19/08), čl. 1, 4–8, 10, 11, 13; Izborni zakon Bosne i Hercegovine čl. 1.10; Ustav Federacije BiH čl. VI.3.

## Readings

* *Only by the vote of the citizens*: 19/08 čl. 6 st. 4 has no word 'samo'. But čl. 1 says the law regulates the recall
  of mayors in the Federation, čl. 5 and 6 are its only ways to an early end, čl. 6 st. 1 to 3 give the council the
  initiative and the decision to start the procedure, and by st. 5 the citizens' decision binds the council. An
  inference. The witness does not need it: there the citizens have voted and have not recalled the mayor
  (`conflict_after_vote`); `no_collision_if_one_way_among_others` is the other reading where no vote was held.
* *Which mayors*: the cantonal provision says 'općinski načelnik' without a limit. That it was written for a mayor the
  council elects (čl. 28 st. 1) is no condition of it. `no_collision_if_only_council_elected` is the control for the reading
  that it is: since 19/08 čl. 4 every mayor is elected by the voters.
* *Votes*: 'glasali' are all who took part in the vote, so a tie or a majority against recalls no one.
* *Two legal orders*: a canton's law and a law of the Federation, neither with a clause that gives way to the other;
  the FBiH framework law 49/06 (čl. 58 st. 4) ended only cantonal provisions contrary to itself, and it says nothing on
  the recall of a mayor.
-/

namespace BihLaw.Findings.Bih2294CrossCheck

def kantonalni (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o lokalnoj samoupravi",
    gazette := "Službene novine Kantona Sarajevo 22/00 – prečišćeni tekst (19/97, 14/00)", article }

def federalni (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/08", article }

/-- The vote of the citizens on the recall. -/
structure Glasanje where
  glasalo : Nat
  zaOpoziv : Nat

/-- A municipal mayor in office, and what has been decided on the end of the mandate. -/
structure Slucaj where
  /-- The unit is a municipality of the canton (not a city). -/
  opcinaKantona : Bool
  /-- The council elected the mayor (else the voters did, 19/08 čl. 4 st. 1). -/
  izabraloVijece : Bool
  izabranihVijecnika : Nat
  /-- Councillors who declared for the dismissal of the mayor. -/
  zaSmjenu : Nat
  /-- The council accepted an initiative for the recall (čl. 6 st. 3, 4). -/
  inicijativaPrihvacena : Bool
  glasanje : Option Glasanje
  /-- A ground of Izborni zakon čl. 1.10 other than a recall has ended the mandate (19/08 čl. 5). -/
  drugiRazlogPrestanka : Bool
  danaOdIzbora : Nat
  godinaLokalnihIzbora : Bool

/-- How the council and the mayor treat the mandate. -/
inductive Mandat where
  | prestao
  | traje
  deriving DecidableEq, Repr

/-- "Općinski načelnik biće smijenjen ako se za njegovu smjenu izjasni dvotrećinska većina izabranih općinskih vijećnika." -/
def smjenaUVijecu : Norm Slucaj Mandat :=
  { source := kantonalni "čl. 28 st. 2",
    scope := fun s => s.opcinaKantona = true ∧ 0 < s.izabranihVijecnika ∧ 2 * s.izabranihVijecnika ≤ 3 * s.zaSmjenu,
    deontic := .duty fun _ c => c = .prestao }

/-- "Mandat načelnika prestaje ukoliko natpolovična većina građana koji su glasali donese odluku o opozivu načelnika." -/
def opozvaliGradjani (s : Slucaj) : Prop :=
  ∃ g, s.glasanje = some g ∧ g.glasalo < 2 * g.zaOpoziv

/-- Čl. 6 st. 4 read with čl. 1, 5 and 6 st. 5 as the only way a recall ends the mandate: without the citizens' majority
for it, and without another ground (čl. 5), the mandate goes on. -/
def samoGradjani : Norm Slucaj Mandat :=
  { source := federalni "čl. 6 st. 4", enacted := 20080417,
    scope := fun s => s.opcinaKantona = true ∧ ¬ opozvaliGradjani s ∧ s.drugiRazlogPrestanka = false,
    deontic := .duty fun _ c => c = .traje }

/-- Čl. 11: "Postupak opoziva načelnika ne može se voditi 100 dana nakon izbora načelnika, niti u izbornoj godini
predviđenoj za lokalne izbore." -/
def zabranaPostupka : Exception Slucaj :=
  { source := federalni "čl. 11",
    holds := fun s => s.danaOdIzbora ≤ 100 ∨ s.godinaLokalnihIzbora = true }

/-- Čl. 6 st. 4 and 5 after a vote, with nothing read into them: "Ako općinsko vijeće donese odluku o prihvaćanju
inicijative …, provodi se postupak u kojem građani odlučuju direktnim tajnim glasanjem."; "Odluka građana je obvezujuća
za općinsko vijeće i načelnika." If the majority is not reached, the council is bound by that. -/
def nakonGlasanja : Norm Slucaj Mandat :=
  { source := federalni "čl. 6 st. 4, 5", enacted := 20080417,
    scope := fun s => s.opcinaKantona = true ∧ s.inicijativaPrihvacena = true ∧ s.glasanje.isSome = true ∧
      ¬ opozvaliGradjani s ∧ s.drugiRazlogPrestanka = false,
    exceptions := [zabranaPostupka],
    deontic := .duty fun _ c => c = .traje }

/-- A mayor elected by the voters 500 days ago, not in an election year. All but five of 25 councillors declare for the
dismissal and accept the initiative; 4000 citizens vote and 1500 of them are for the recall. -/
def witness : Slucaj :=
  { opcinaKantona := true, izabraloVijece := false, izabranihVijecnika := 25, zaSmjenu := 20,
    inicijativaPrihvacena := true, glasanje := some ⟨4000, 1500⟩, drugiRazlogPrestanka := false,
    danaOdIzbora := 500, godinaLokalnihIzbora := false }

theorem witness_nije_opozvan : ¬ opozvaliGradjani witness := by
  intro ⟨g, hg, h⟩
  simp only [witness, Option.some.injEq] at hg
  subst hg
  simp at h

theorem razliciti_poreci (e f : String) : (kantonalni e).jurisdiction ≠ (federalni f).jurisdiction := by
  simp [kantonalni, federalni]

/-- Twenty of 25 councillors, more than two thirds, are for the dismissal, so the cantonal law dismisses the mayor
of `witness`; the citizens did not recall the mayor and nothing else ended the mandate, so the federal law keeps the
mayor in office. -/
theorem conflict : GenuineConflict smjenaUVijecu samoGradjani := by
  refine ⟨witness, ⟨⟨by simp [smjenaUVijecu, witness], by simp [smjenaUVijecu]⟩,
    ⟨⟨rfl, witness_nije_opozvan, rfl⟩, by simp [samoGradjani]⟩, ?_⟩,
    unsettled_of_order_ne (razliciti_poreci _ _) (fun h => h) (fun h => h)⟩
  rintro c ⟨h₁, h₂⟩
  cases h₁.symm.trans h₂

/-- The same without reading 'only' into čl. 6 st. 4: the citizens' vote that was held binds the council. -/
theorem conflict_after_vote : GenuineConflict smjenaUVijecu nakonGlasanja := by
  refine ⟨witness, ⟨⟨by simp [smjenaUVijecu, witness], by simp [smjenaUVijecu]⟩,
    ⟨⟨rfl, rfl, rfl, witness_nije_opozvan, rfl⟩, by simp [nakonGlasanja, zabranaPostupka, witness]⟩, ?_⟩,
    unsettled_of_order_ne (razliciti_poreci _ _) (fun h => h) (fun h => h)⟩
  rintro c ⟨h₁, h₂⟩
  cases h₁.symm.trans h₂

/-- Control: if čl. 6 were one way among others, a dismissal by the council with no vote of the citizens would not
collide with it. -/
theorem no_collision_if_one_way_among_others (s : Slucaj) (h : s.glasanje = none) :
    ¬ Collide smjenaUVijecu nakonGlasanja s := by
  intro ⟨_, ⟨⟨_, _, hg, _⟩, _⟩, _⟩
  rw [h] at hg
  cases hg

/-- The cantonal provision read as reaching only a mayor the council elected. -/
def smjenaIzabranogUVijecu : Norm Slucaj Mandat :=
  { smjenaUVijecu with scope := fun s => smjenaUVijecu.scope s ∧ s.izabraloVijece = true }

/-- Control: on that reading it governs no mayor elected by the voters, and nothing collides. -/
theorem no_collision_if_only_council_elected (s : Slucaj) (h : s.izabraloVijece = false) :
    ¬ Collide smjenaIzabranogUVijecu samoGradjani s := by
  intro ⟨⟨⟨_, hv⟩, _⟩, _⟩
  rw [h] at hv
  cases hv

end BihLaw.Findings.Bih2294CrossCheck
