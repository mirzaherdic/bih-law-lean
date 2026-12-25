import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2270: the special supplement of a Kanton 10 police officer: 30 % for every officer (čl. 96 st. 1) and set by the minister depending on the risk, responsibility, complexity or conditions of the post (čl. 96 st. 3)

Zakon o policijskim službenicima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, 10/26; the amendments applied in
`corpus/`, čl. 96 st. 1 read also in the transcription of 10/26 čl. 7). Formalized in MH-1694.

* Čl. 96 st. 1 (as 10/26 čl. 7 worded it, in force 26. 8. 2026): "Zbog prirode poslova koje obavljaju, njihove složenosti,
  rizika, odgovornosti, ovlaštenja koja primjenjuju i poslova za čije se obavljanje izdaju posebna sigurnosna ovlaštenja
  policijski službenik ima pravo na poseban (trajni) dodatak na plaću od 30% na neto plaću policijskog službenika, bez minulog
  rada iz članka 6. stavak (1) Zakona."
* Čl. 96 st. 3 (11/23, unchanged): "Dodatak iz stavka (1) ovog članka utvrđuje ministar na prijedlog policijskog komesara
  zavisno od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima."

**How it came about.** In 11/23 st. 1 gave a supplement "do 30 % od osnovne plaće", a ceiling below which the minister could grade
by the criteria of st. 3 (`apart_before_2026`). 10/26 made it a fixed share and left st. 3 as it was.

**A finding of its own beside BIH-0961.** The pay law's čl. 10 st. 1 and 3 have the same words. They are provisions of another act:
repairing one article leaves the other as it is. Čl. 95 sends pay to that law ("na način i pod uvjetima utvrđenim Zakonom o plaćama i
naknadama policijskih službenika Kantona 10"), but its čl. 10 has both rules too, so the reference chooses neither paragraph.

**Both govern.** St. 3 speaks of "Dodatak iz stavka (1)", the same supplement of the same officers. The supplements of st. 2 (Special
Police, explosives protection) and st. 4 (single posts, special circumstances) come on top ("Uz dodatak iz stavka (1)") and are not
modelled. "Na određenim radnim mjestima" says where the criteria are measured; st. 5 has the posts of st. 1 and 3 defined in the
rulebook on internal organization and takes no officer out of st. 1.

**Reading of st. 3.** What is set "zavisno od" the criteria is not the same at two posts that differ in them: another amount, or the
supplement at one post and none at the other. Both are unequal shares. If the minister's act only confirmed 30 % for all, both
paragraphs could be honoured (`apart_if_confirmation`), but "zavisno od" would then mean nothing; that reading is not taken.

**Open term.** The law gives no measure of the criteria. Whether two posts differ in them is for the minister to find, so the theorem
takes that finding as a hypothesis; without a difference nothing collides (`apart_if_posts_equal`).

**Priority.** One article: the same scope, no clause that orders the paragraphs. That the words of st. 1 are later does not order them:
provisions of one consolidated act are not ordered by *posterior* (`docs/method/formalizing.md`), and 10/26 replaced st. 1 of this very
article and left st. 3 standing.
-/

namespace BihLaw.Findings.Bih2270

open BihLaw

/-- Two persons whose supplement under st. 1 is to be set. -/
structure Setting where
  /-- čl. 2 st. 1: both are "uposlene u Upravi policije Ministarstva unutarnjih poslova Kantona 10" -/
  bothInPoliceAdministration : Bool
  /-- čl. 2 st. 2: both are "ovlašteni primjenjivati policijske ovlasti … i postupati kao ovlaštene službene osobe" -/
  bothAuthorized : Bool

/-- The supplement of st. 1 as set for each, in per cent of the base of st. 1; 0 is none. -/
structure Supplements where
  first : Nat
  second : Nat
  /-- "na prijedlog policijskog komesara" -/
  proposedByCommissioner : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o policijskim službenicima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article }

/-- Both are police officers under čl. 2 st. 1 and 2. -/
def Officers (s : Setting) : Prop :=
  s.bothInPoliceAdministration = true ∧ s.bothAuthorized = true

/-- The posts of the two differ in the criteria of st. 3. -/
def postsDiffer : OpenTerm Setting :=
  { term := "zavisno od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima",
    source := src "čl. 96 st. 3",
    decidedBy := "the minister of internal affairs, on the police commissioner's proposal",
    why := "the law gives no measure of risk, responsibility, complexity or special working conditions" }

/-- Čl. 96 st. 1 (quoted above). Condition: a police officer; both are. Compliant: 30 % for each. -/
def flat : Norm Setting Supplements :=
  { source := src "čl. 96 st. 1",
    enacted := 20260826,
    scope := Officers,
    deontic := .duty fun _ c => c.first = 30 ∧ c.second = 30 }

/-- Čl. 96 st. 3 (quoted above). Condition: the supplement of st. 1, so again a police officer. Compliant: set on the
commissioner's proposal, and not the same at two posts that differ in the criteria. -/
def graded : Norm Setting Supplements :=
  { source := src "čl. 96 st. 3",
    enacted := 20231230,
    scope := Officers,
    deontic := .duty fun s c => c.proposedByCommissioner = true ∧ (postsDiffer.Holds s → c.first ≠ c.second) }

/-- Two officers of the police administration of Kanton 10. -/
def witness : Setting := { bothInPoliceAdministration := true, bothAuthorized := true }

/-- The witness in words: two police officers, outside st. 2 and 4, serve at posts that the minister finds to differ in risk (say, an
intervention unit and a desk). St. 1 gives each of them 30 %. St. 3 has the minister set that same supplement depending on the risk, so
the two do not get the same share. Equal shares break st. 3, unequal shares break st. 1, and nothing in the act orders the two. -/
theorem conflict (h : Determined [postsDiffer] witness) : GenuineConflict flat graded :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ hc => hc.2.2 (h postsDiffer (by simp)) (hc.1.1.trans hc.1.2.symm)⟩,
   unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where the posts do not differ in the criteria, 30 % for both honours both paragraphs. -/
theorem apart_if_posts_equal (s : Setting) (h : ¬ postsDiffer.Holds s) : ¬ Collide flat graded s :=
  fun hc => hc.2.2 ⟨30, 30, true⟩ ⟨⟨rfl, rfl⟩, rfl, fun hd => absurd hd h⟩

/-- St. 3 on the reading not taken: the minister's act only confirms what st. 1 gives. -/
def confirming : Norm Setting Supplements :=
  { graded with deontic := .duty fun _ c => c.proposedByCommissioner = true }

/-- On that reading both paragraphs can always be honoured. -/
theorem apart_if_confirmation (s : Setting) : ¬ Collide flat confirming s :=
  fun hc => hc.2.2 ⟨30, 30, true⟩ ⟨⟨rfl, rfl⟩, rfl⟩

/-- St. 1 as 11/23 had it, a ceiling: "do 30 % od osnovne plaće". -/
def ceiling : Norm Setting Supplements :=
  { flat with enacted := 20231230, deontic := .duty fun _ c => c.first ≤ 30 ∧ c.second ≤ 30 }

/-- Control: before 10/26 the minister could always honour both paragraphs (30 % and 20 %). -/
theorem apart_before_2026 (s : Setting) : ¬ Collide ceiling graded s :=
  fun hc => hc.2.2 ⟨30, 20, true⟩ ⟨⟨by decide, by decide⟩, rfl, fun _ => by decide⟩

end BihLaw.Findings.Bih2270
