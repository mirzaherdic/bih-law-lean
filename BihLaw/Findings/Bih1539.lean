import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1539: membership of an attorney (pravobranitelj) in a municipal election commission: allowed (Izborni zakon BiH čl. 2.12 st. 4) vs no other service or job (Zapadnohercegovački kanton, Zakon o pravobraniteljstvu čl. 36)

Formalized in MH-1065.

Izborni zakon Bosne i Hercegovine:
* čl. 2.12 st. 4: 'Član općinske izborne komisije može biti predsjednik ili sudija redovnog suda, pravobranilac, sekretar općinskog
  vijeća, … i druge osobe, ako ispunjavaju uvjete određene članom 2.2 ovog zakona, a nemaju smetnji iz člana 2.3. ovog zakona.'
* čl. 2.12 st. 7: 'Član općinske izborne komisije ne može biti zastupnik odnosno punomoćnik političkog subjekta koji učestvuje na
  izborima, niti lice koje je pravosnažnom sudskom presudom osuđeno na kaznu zatvora u trajanju od šest mjeseci ili duže.'
* čl. 2.12 st. 9: 'Članovi izbornih komisija osnovne izborne jedinice imaju pravo na stalnu mjesečnu naknadu za svoj rad.'
* čl. 2.2 st. 1, 2: 'lice sa pravom glasa', 's odgovarajućom stručnom spremom i iskustvom u provođenju izbora'.

Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj, čl. 36:
* fifth paragraph: 'Pravobranitelj, odnosno njegov zamjenik, ne može obavljati drugu službu ili posao.'
* sixth paragraph: 'Posebnim pravilnikom utvrdit će se koja služba odnosno posao nije spojiv sa službom pravobranitelja, … sukladno
  odredbi stavka 5. ovog članka …'

The rulebook made under it (18/12) does not name election commissions. Its čl. 2 and 3 ban judicial, prosecutorial, lawyer's and
notary's work and boards of legal persons; čl. 4 any other service or job 'koji bi mogli utjecati na njihovu samostalnost i
objektivnost ili bi se time umanjio njihov ugled ili je inače nespojiv s obnašanjem pravobraniteljske dužnosti'; čl. 5 and 6 allow
writing, meetings, drafting of regulations, 'druge slične aktivnosti' and teaching.

Modelling choices.
* Situation: a person whom the municipal council may appoint to the commission. Conduct: whether they serve on it.
* **Open term.** Whether the membership is a 'druga služba ili posao' in the sense of the ban is not decided by the text: st. 9
  speaks of 'rad' paid by the month, which speaks for it, while the sixth paragraph leaves the list to the rulebook, whose only fitting
  clause (čl. 4) is itself open. So the theorem takes the determination as a hypothesis (`conflict`).
* The state norm is read as a permission to serve given to the person whom it names by their office. Read as a mere list of those
  eligible, which leaves each profession's own bans in force, it allows nothing the canton forbids (`no_collision_eligibility`).
* A deputy is under the cantonal ban too, but čl. 2.12 st. 4 names only the 'pravobranilac'; a deputy comes in as one of the
  'druge osobe', so the witness is an attorney.
* Two legal orders, no clause of either text yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1539

inductive Post where
  | attorney
  | deputy
  | none
  deriving Repr, DecidableEq

/-- A person who may be appointed to a municipal election commission. -/
structure Person where
  /-- The post in a cantonal, city or municipal attorney's office of the canton. -/
  post : Post
  /-- čl. 2.2 st. 1: 'lice sa pravom glasa'. -/
  rightToVote : Bool
  /-- čl. 2.2 st. 2: 's odgovarajućom stručnom spremom i iskustvom u provođenju izbora'. -/
  qualified : Bool
  /-- An obstacle of čl. 2.3. -/
  obstacle : Bool
  /-- čl. 2.12 st. 7: represents a political subject, or sentenced to six months or more. -/
  barred : Bool
  deriving Repr

inductive Conduct where
  | serves
  | doesNotServe
  deriving Repr, DecidableEq

def electionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

def attorneySource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19",
    article := "čl. 36" }

/-- Whether serving on the commission is another service or job in the sense of čl. 36, fifth paragraph. -/
def otherServiceOrJob : OpenTerm Person :=
  { term := "drugu službu ili posao"
    source := attorneySource
    decidedBy := "the cantonal minister of justice and administration by the rulebook of the sixth paragraph, and in a single case the body that decides on the attorney's removal, under court review"
    why := "the law does not define it and leaves the incompatible services and jobs to a rulebook; the rulebook (18/12) does not name election commissions, and its general clause (čl. 4) turns on independence, reputation and compatibility" }

/-- čl. 2.12 st. 7. -/
def barredException : Exception Person :=
  { source := electionSource "čl. 2.12 st. 7", holds := fun p => p.barred = true }

/-- čl. 2.12 st. 4 (quoted above). Conditions encoded: an attorney; the conditions of čl. 2.2; no obstacle of čl. 2.3. Exception:
čl. 2.12 st. 7. Allowed: to serve, or not to. -/
def mayServe : Norm Person Conduct :=
  { source := electionSource "čl. 2.12 st. 4"
    scope := fun p => p.post = .attorney ∧ p.rightToVote = true ∧ p.qualified = true ∧ p.obstacle = false
    exceptions := [barredException]
    deontic := .permission fun _ _ => True }

/-- čl. 36, fifth paragraph (quoted above). Conditions encoded: an attorney or deputy. Compliant: not to serve, where serving is another
service or job in the sense of the ban. -/
def noOtherJob : Norm Person Conduct :=
  { source := attorneySource
    enacted := 20071013
    scope := fun p => p.post = .attorney ∨ p.post = .deputy
    deontic := .duty fun p c => otherServiceOrJob.Holds p → c = .doesNotServe }

/-- Witness: the municipal attorney of Široki Brijeg, a voter with the qualification and electoral experience asked for, no obstacle of
čl. 2.3, not a party's representative and never sentenced. -/
def witness : Person :=
  { post := .attorney, rightToVote := true, qualified := true, obstacle := false, barred := false }

theorem state_applies : mayServe.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [mayServe, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [barredException, witness]

theorem canton_applies : noOtherJob.applies witness :=
  Norm.applies_of_no_exceptions rfl (Or.inl rfl)

theorem unsettled : ¬ Settled mayServe noOtherJob ∧ ¬ Settled noOtherJob mayServe :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- If the membership is held to be another service or job, the attorney may serve on the commission by the state law and may not by the
cantonal one. -/
theorem conflict (h : Determined [otherServiceOrJob] witness) : GenuineConflict mayServe noOtherJob :=
  ⟨witness, ⟨state_applies, canton_applies,
    ⟨.serves, trivial, fun hd => Conduct.noConfusion (hd (h _ (List.mem_singleton.mpr rfl)))⟩⟩, unsettled⟩

/-- Control: where the membership is not another service or job (a public duty, or work the rulebook leaves free), nothing collides. -/
theorem no_collision_if_not_job (p : Person) (h : ¬ otherServiceOrJob.Holds p) : ¬ Collide mayServe noOtherJob p := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun hh => absurd hh h

/-- Čl. 2.12 st. 4 read as a list of those eligible only: the state law allows a person to serve so far as the rules of their own
profession do. -/
def eligibleOnly : Norm Person Conduct :=
  { mayServe with deontic := .permission fun p c => otherServiceOrJob.Holds p → c = .doesNotServe }

/-- Control: on that reading nothing collides. The finding rests on the state norm allowing the service itself. -/
theorem no_collision_eligibility (p : Person) : ¬ Collide eligibleOnly noOtherJob p := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn hp

end BihLaw.Findings.Bih1539
