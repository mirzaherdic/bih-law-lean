import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1574: attorneys and deputies in Zapadnohercegovački kanton teaching in higher education: allowed (Pravilnik 18/12 čl. 6) vs no other service or job (Zakon o pravobraniteljstvu čl. 36, fifth paragraph)

Formalized in MH-1085. Compare BIH-1539 (the same ban against the Election Law).

Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj (ZOP), čl. 36:
* fifth paragraph: 'Pravobranitelj, odnosno njegov zamjenik, ne može obavljati drugu službu ili posao.'
* sixth paragraph: 'Posebnim pravilnikom utvrdit će se koja služba odnosno posao nije spojiv sa službom pravobranitelja, odnosno
  njegovog zamjenika, sukladno odredbi stavka 5. ovog članka, koji će donijeti ministar pravosuđa i uprave …'

Pravilnik o službama odnosno poslovima koji nisu spojivi sa službom pravobranitelja i zamjenika pravobranitelja (18/12):
* čl. 6: 'Županijski pravobranitelj i njegov zamjenik te Općinski pravobranitelji i njihovi zamjenici mogu bez posebnog dopuštenja
  sudjelovati u nastavnom procesu kao predavači ili ispitivači u visokoškolskom sustavu obrazovanja.'
* čl. 5: the same persons 'mogu bez posebnog dopuštenja pisati stručne ili znanstvene radove, sudjelovati u radu stručnih ili
  znanstvenih skupova, sudjelovati u izradi nacrta propisa, te sudjelovati u drugim sličnim aktivnostima.'
* čl. 7 st. 1: they must first inform the minister in writing 'o svakom poslu iz članka 5. i 6. ovog Pravilnika kojeg se žele primiti';
  st. 2: the minister 'može zabraniti obavljanje poslova iz članka 5. i 6. samo ukoliko predmetno pravobraniteljstvo ima veće zaostatke
  u radu'.

Modelling choices.
* Situation: a person in an attorney's office and an activity offered to them. Conduct: whether they inform the minister and whether they
  take it up.
* **Open term.** Whether the activity is 'druga služba ili posao' in the sense of the fifth paragraph is not defined by the law, as in
  BIH-1539; the theorem takes it as a hypothesis. The rulebook itself calls the activities of its čl. 5 and 6 'posao' (čl. 7), which
  speaks for it; a single paper or meeting (čl. 5) is more doubtful than a lecturer's post (čl. 6), so the witness is the latter.
* Čl. 7 st. 1 is a condition of the lawful conduct, čl. 7 st. 2 an exception (the minister has banned the work).
* City attorneys came into the law with 21/17; the rulebook does not name them, so its permission does not reach them.
* The sixth paragraph has the minister determine what is incompatible 'sukladno odredbi stavka 5.': it gives a power to list, in line
  with the ban, and none to allow. It is not a clause by which the law yields to the rulebook, so no `yields` is set. The other reading,
  on which only what the rulebook lists is banned, leaves no collision (`no_collision_if_list_decides`); it is the main doubt.
* Priority: law above bylaw; *lex superior* names the norm to apply (`prevails`) and does not settle (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih1574

open BihLaw

inductive Office where
  | cantonal
  | municipal
  | city
  deriving DecidableEq, Repr

inductive Activity where
  /-- lecturer or examiner in higher education (rulebook čl. 6) -/
  | teaching
  /-- papers, professional meetings, drafting of regulations and the like (rulebook čl. 5) -/
  | professional
  /-- anything else -/
  | other
  deriving DecidableEq, Repr

/-- An attorney or deputy (the two are treated alike by both acts) and an activity offered to them. -/
structure Offer where
  office : Office
  activity : Activity
  /-- The minister has banned it because of a larger backlog (rulebook čl. 7 st. 2). -/
  bannedForBacklog : Bool
  deriving DecidableEq, Repr

structure Conduct where
  /-- The minister was informed in writing beforehand (rulebook čl. 7 st. 1). -/
  informed : Bool
  takesUp : Bool
  deriving DecidableEq, Repr

def zopSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19",
    article := "čl. 36" }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o službama odnosno poslovima koji nisu spojivi sa službom pravobranitelja i zamjenika pravobranitelja",
    gazette := "Narodne novine Županije Zapadnohercegovačke 18/12", article }

/-- ZOP čl. 36, fifth paragraph: 'drugu službu ili posao'. -/
def otherServiceOrJob : OpenTerm Offer :=
  { term := "drugu službu ili posao"
    source := zopSource
    decidedBy := "the body that decides on the attorney's removal, under court review; the minister of justice and administration determines by rulebook what is incompatible"
    why := "the law does not define it" }

/-- ZOP čl. 36, fifth paragraph (quoted above). Conditions encoded: any attorney or deputy (every situation). Compliant: what is another
service or job is not taken up. In force 13. 10. 2007. -/
def noOtherJob : Norm Offer Conduct :=
  { source := zopSource
    enacted := 20071013
    scope := fun _ => True
    deontic := .duty fun o c => otherServiceOrJob.Holds o → c.takesUp = false }

/-- Rulebook čl. 6 (and čl. 5) with čl. 7 (quoted above). Conditions encoded: a cantonal or municipal attorney or deputy; the activity.
Exception: the minister's ban (čl. 7 st. 2). Allowed: to take it up after informing the minister, or not to. In force 30. 11. 2012. -/
def mayTakeUp (article : String) (a : Activity) : Norm Offer Conduct :=
  { source := rulebookSource article
    enacted := 20121130
    scope := fun o => (o.office = .cantonal ∨ o.office = .municipal) ∧ o.activity = a
    exceptions := [{ source := rulebookSource "čl. 7 st. 2", holds := fun o => o.bannedForBacklog = true }]
    deontic := .permission fun _ c => c.takesUp = true → c.informed = true }

/-- Rulebook čl. 6. -/
def mayTeach : Norm Offer Conduct := mayTakeUp "čl. 6" .teaching

theorem unsettled (article : String) (a : Activity) :
    ¬ Settled (mayTakeUp article a) noOtherJob ∧ ¬ Settled noOtherJob (mayTakeUp article a) :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

theorem rulebook_applies (article : String) (o : Offer) (ho : o.office = .cantonal ∨ o.office = .municipal)
    (hb : o.bannedForBacklog = false) : (mayTakeUp article o.activity).applies o := by
  refine ⟨⟨ho, rfl⟩, ?_⟩
  intro e he
  simp only [mayTakeUp, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [hb]

/-- Any activity the rulebook allows and the law's ban covers is a genuine conflict. -/
theorem conflict_of_job (article : String) (o : Offer) (ho : o.office = .cantonal ∨ o.office = .municipal)
    (hb : o.bannedForBacklog = false) (hj : Determined [otherServiceOrJob] o) :
    GenuineConflictAt (mayTakeUp article o.activity) noOtherJob o :=
  ⟨⟨rulebook_applies article o ho hb, Norm.applies_of_no_exceptions rfl trivial, ⟨true, true⟩, fun _ => rfl,
    fun h => Bool.noConfusion (h (hj _ (List.Mem.head _)))⟩, unsettled article o.activity⟩

/-- Witness: a deputy cantonal attorney is offered a lecturer's post at a faculty; the office has no backlog and the minister bans nothing. -/
def witness : Offer := { office := .cantonal, activity := .teaching, bannedForBacklog := false }

/-- The deputy informs the minister and takes the post: rulebook čl. 6 allows it, and čl. 36 of the law forbids it if the post is 'drugi
posao'. -/
theorem conflict (hj : Determined [otherServiceOrJob] witness) : GenuineConflict mayTeach noOtherJob :=
  ⟨witness, conflict_of_job "čl. 6" witness (Or.inl rfl) rfl hj⟩

/-- The law is the norm to apply; this does not settle the collision. -/
theorem prevails : Prevails noOtherJob mayTeach witness :=
  (superior_beats_posterior (a := noOtherJob) (b := mayTeach) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (rulebook_applies "čl. 6" witness (Or.inl rfl) rfl)).2

/-- Control: if the activity is no other service or job, the law forbids nothing. -/
theorem no_collision_if_not_job (article : String) (a : Activity) (o : Offer) (h : ¬ otherServiceOrJob.Holds o) :
    ¬ Collide (mayTakeUp article a) noOtherJob o :=
  fun ⟨_, _, _, _, hn⟩ => hn fun hj => absurd hj h

/-- The reading not taken: under the sixth paragraph only the work the rulebook lists as incompatible is banned. -/
def banByList (listed : Offer → Prop) : Norm Offer Conduct :=
  { noOtherJob with deontic := .duty fun o c => listed o → c.takesUp = false }

/-- On that reading nothing collides, as the rulebook does not list what it allows. -/
theorem no_collision_if_list_decides (listed : Offer → Prop) (article : String) (a : Activity)
    (h : ∀ o, o.activity = a → ¬ listed o) (o : Offer) : ¬ Collide (mayTakeUp article a) (banByList listed) o :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun hl => absurd hl (h o ha.1.2)

end BihLaw.Findings.Bih1574
