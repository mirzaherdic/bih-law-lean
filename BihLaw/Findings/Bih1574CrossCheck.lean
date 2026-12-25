import BihLaw.Defeasible

/-!
# BIH-1574, cross-check (MH-1434)

Attorneys and deputies in Zapadnohercegovački kanton who teach at a university or take part in drafting regulations:
allowed without special leave (Pravilnik 18/12 čl. 5, 6) against no other service or job (Zakon o pravobraniteljstvu
čl. 36, fifth paragraph). Written from the articles alone, before the first formalization was opened.

Čl. 36 leaves two readings, both formalized:

* `potpuna`: the fifth paragraph bans every other service or job, and the rulebook of the sixth paragraph can only
  name what is banned ('sukladno odredbi stavka 5.').
* `prekoPravilnika`: the sixth paragraph leaves it to the rulebook to settle which services and jobs are
  incompatible ('Posebnim pravilnikom utvrdit će se koja služba odnosno posao nije spojiv'), so the ban reaches those
  only. For it: if every job were banned, there would be nothing to settle.

The conflict exists on the first reading only (`conflict`, `bez_sudara_preko_pravilnika`).
-/

namespace BihLaw.Findings.Bih1574CrossCheck

inductive Tko where
  | zupanijski | opcinski | gradski
  deriving DecidableEq

inductive Aktivnost where
  /-- rulebook čl. 6: lecturer or examiner in higher education -/
  | nastava
  /-- čl. 5: taking part in drafting regulations -/
  | nacrtPropisa
  /-- čl. 5: professional or scientific papers and meetings -/
  | strucniRad
  /-- čl. 2: judge, prosecutor, lawyer or notary, also temporary work there -/
  | pravosudnaSluzba
  /-- čl. 3: member of a managing or supervisory board -/
  | upravniOdbor
  deriving DecidableEq

structure Situacija where
  tko : Tko
  /-- a deputy; otherwise the attorney -/
  zamjenik : Bool
  aktivnost : Aktivnost
  /-- the minister was told in writing beforehand (čl. 7 st. 1) -/
  izvijestio : Bool
  /-- the minister forbade it for the office's larger backlog (čl. 7 st. 2) -/
  zabranio : Bool

/-- Whether the attorney does the activity. -/
abbrev Obavlja := Bool

def zakonIzvor : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19"
    article := "čl. 36" }

def pravilnikIzvor (clan : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o službama odnosno poslovima koji nisu spojivi sa službom pravobranitelja i zamjenika pravobranitelja"
    gazette := "Narodne novine Županije Zapadnohercegovačke 18/12"
    article := clan }

/-- 'drugu službu ili posao' (čl. 36, fifth paragraph): not defined by the law. The rulebook itself calls each
activity of its čl. 5 and 6 a job ('o svakom poslu iz članka 5. i 6.', čl. 7 st. 1), but that does not bind the law. -/
def drugiPosao : OpenTerm Situacija :=
  { term := "drugu službu ili posao"
    source := zakonIzvor
    decidedBy := "the minister of justice and administration by the rulebook of the sixth paragraph; in a single case the body that removes the attorney, under court review"
    why := "the law does not define another service or job" }

inductive Citanje where
  | potpuna | prekoPravilnika

/-- What the rulebook names as incompatible: čl. 2 and 3. Its čl. 4 is a general clause for what could affect
independence, objectivity or reputation; čl. 5 and 6 speak of the activities they allow. -/
def pravilnikZabranjuje : Aktivnost → Prop
  | .pravosudnaSluzba | .upravniOdbor => True
  | _ => False

/-- Čl. 36, fifth paragraph: 'Pravobranitelj, odnosno njegov zamjenik, ne može obavljati drugu službu ili posao.' It
binds the cantonal, city and municipal attorneys and their deputies (čl. 8, 20a). -/
def zakon (r : Citanje) : Norm Situacija Obavlja :=
  { source := zakonIzvor
    enacted := 20071013
    scope := fun s => drugiPosao.Holds s ∧
      match r with
      | .potpuna => True
      | .prekoPravilnika => pravilnikZabranjuje s.aktivnost
    deontic := .duty fun _ obavlja => obavlja = false }

/-- Rulebook čl. 5: 'mogu bez posebnog dopuštenja pisati stručne ili znanstvene radove, sudjelovati u radu stručnih
ili znanstvenih skupova, sudjelovati u izradi nacrta propisa'; čl. 6: 'mogu bez posebnog dopuštenja sudjelovati u
nastavnom procesu kao predavači ili ispitivači u visokoškolskom sustavu obrazovanja'. Persons: 'Županijski
pravobranitelj i njegov zamjenik te Općinski pravobranitelji i njihovi zamjenici' (city attorneys are not named).
The minister has to be told first (čl. 7 st. 1) and may forbid it only for backlogs (čl. 7 st. 2: the exception). -/
def pravilnik : Norm Situacija Obavlja :=
  { source := pravilnikIzvor "čl. 5, 6, 7 st. 1"
    enacted := 20121130
    scope := fun s => (s.tko = .zupanijski ∨ s.tko = .opcinski) ∧
      (s.aktivnost = .nastava ∨ s.aktivnost = .nacrtPropisa ∨ s.aktivnost = .strucniRad) ∧ s.izvijestio = true
    exceptions := [{ source := pravilnikIzvor "čl. 7 st. 2", holds := fun s => s.zabranio = true }]
    deontic := .permission fun _ obavlja => obavlja = true }

def svjedok (a : Aktivnost) : Situacija :=
  { tko := .zupanijski, zamjenik := false, aktivnost := a, izvijestio := true, zabranio := false }

theorem pravilnik_vazi (a : Aktivnost) (h : a = .nastava ∨ a = .nacrtPropisa ∨ a = .strucniRad) :
    pravilnik.applies (svjedok a) := by
  refine ⟨⟨Or.inl rfl, h, rfl⟩, ?_⟩
  intro e he
  simp only [pravilnik, List.mem_singleton] at he
  subst he
  simp [svjedok]

theorem sukob_za (a : Aktivnost) (h : a = .nastava ∨ a = .nacrtPropisa ∨ a = .strucniRad)
    (hp : Determined [drugiPosao] (svjedok a)) : GenuineConflict pravilnik (zakon .potpuna) :=
  ⟨svjedok a,
    ⟨pravilnik_vazi a h,
      Norm.applies_of_no_exceptions rfl ⟨hp _ (List.mem_singleton.2 rfl), trivial⟩,
      true, rfl, fun h => Bool.noConfusion (show true = false from h)⟩,
    unsettled_of_rank_ne (by simp [pravilnik, pravilnikIzvor, zakon, zakonIzvor]) (fun h => h) (fun h => h)⟩

/-- On the full ban. Witness: the cantonal attorney, having told the minister in writing, lectures at a university. The
rulebook allows it without leave; čl. 36 forbids any other job, if the teaching is one. -/
theorem conflict (hp : Determined [drugiPosao] (svjedok .nastava)) : GenuineConflict pravilnik (zakon .potpuna) :=
  sukob_za .nastava (Or.inl rfl) hp

/-- The same for taking part in drafting a regulation (čl. 5). -/
theorem conflict_nacrt (hp : Determined [drugiPosao] (svjedok .nacrtPropisa)) :
    GenuineConflict pravilnik (zakon .potpuna) :=
  sukob_za .nacrtPropisa (Or.inr (Or.inl rfl)) hp

/-- On the other reading, where čl. 36 bans what the rulebook names as incompatible, nothing collides anywhere. -/
theorem bez_sudara_preko_pravilnika : ¬ GenuineConflict pravilnik (zakon .prekoPravilnika) := by
  intro ⟨s, ⟨hp, hz, _⟩, _⟩
  have h2 : pravilnikZabranjuje s.aktivnost := hz.1.2
  rcases hp.1.2.1 with h | h | h <;> rw [h] at h2 <;> exact h2

end BihLaw.Findings.Bih1574CrossCheck
