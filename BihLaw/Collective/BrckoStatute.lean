import BihLaw.Collective.Composition

/-!
# BihLaw.Collective.BrckoStatute: joint compliance inside the Brčko Statute (MH-1462)

Text read: Statut Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 17/08, consolidated
39/09, Amendment I 40/26), in `corpus/`. Two groups of its provisions put several time limits or several counts on one
course of conduct, and are asked here together (the pattern of `BihLaw.Collective.Composition`, MH-364):

* **The yearly budget** (čl. 41 st. 1–3): submitted at least 90 days and adopted at least 30 days before the fiscal
  year ends, considered during one month before it is adopted, made public before the first discussion.
* **The votes of the constituent peoples** (čl. 23 st. 1, 33 st. 3, 33a st. 1–5): the majority of all elected
  deputies together with the affirmative votes from each constituent people.

The answer is yes for both, so nothing here is a finding (`docs/collective.md`, "Recording").

Readings:

* Čl. 41: days are counted back from the end of the fiscal year. 'Mjesec dana' is 28 to 31 days; the theorem holds for
  every length up to 60.
* Čl. 43 ('O izmjenama će se raspravljati i odlučivati u skladu s članom 41') is read as sending budget amendments to
  the way čl. 41 has the budget discussed and decided (st. 2 second sentence, 3 and 5), not to its limits counted from
  the end of the fiscal year: those are set for the yearly budget ('prijedlog godišnjeg budžeta', 'budžet Distrikta').
  `amendment_literal_iff` states what the other reading would mean: a shortfall that appears in the last 90 days of the
  year could not be met by an amendment at all, though čl. 43 is written for an unforeseen one.
* Čl. 33a: st. 4 and 5 ('smatra se kao jedna trećina') fix the third for three to eight deputies present, st. 2 caps it
  at three. St. 3 postpones the vote while a people has at most two deputies present 'iz opravdanih razloga', so the
  bands are asked from three on.
-/

namespace BihLaw.Collective.BrckoStatute

open BihLaw BihLaw.Collective BihLaw.Collective.Composition

def statute (article : String) : Source :=
  { jurisdiction := .brcko, rank := .constitution,
    act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26", article }

/-! ## The yearly budget (čl. 41 st. 1–3) -/

/-- The conduct: each step as a number of days before the end of the fiscal year (a larger number is earlier). -/
structure Timetable where
  /-- The mayor submits the proposal to the Assembly. -/
  submitted : Nat
  /-- The proposal is available to the public and delivered to the citizens' associations. -/
  published : Nat
  /-- The Assembly begins to consider it at its regular sessions. -/
  considered : Nat
  /-- The Assembly adopts the budget. -/
  adopted : Nat
  deriving DecidableEq, Repr

/-- čl. 41 st. 1: 'podnosi Skupštini prijedlog godišnjeg budžeta … najmanje devedeset (90) dana prije isteka svake
fiskalne godine'. -/
def submission : Norm Nat Timetable :=
  rule (statute "čl. 41 st. 1") (fun _ => True) (fun _ t => 90 ≤ t.submitted)

/-- čl. 41 st. 2: 'Skupština usvaja budžet Distrikta najmanje trideset (30) dana prije isteka svake fiskalne
godine.' -/
def adoption : Norm Nat Timetable :=
  rule (statute "čl. 41 st. 2") (fun _ => True) (fun _ t => 30 ≤ t.adopted)

/-- čl. 41 st. 2 (Amendment I): 'razmatra predloženi budžet na svakoj od svojih redovno zakazanih sjednica u toku
perioda od mjesec dana prije odobravanja budžeta'. The situation is the length of that period in days; what is
considered is a proposal already submitted. -/
def consideration : Norm Nat Timetable :=
  rule (statute "čl. 41 st. 2") (fun _ => True)
    (fun period t => t.adopted + period ≤ t.considered ∧ t.considered ≤ t.submitted)

/-- čl. 41 st. 3: 'Nakon podnošenja budžeta i prije prve diskusije na Skupštini, prijedlog budžeta bit će dostupan
javnosti'. -/
def publication : Norm Nat Timetable :=
  rule (statute "čl. 41 st. 3") (fun _ => True)
    (fun _ t => t.published ≤ t.submitted ∧ t.considered ≤ t.published)

def budgetRules : List (Norm Nat Timetable) := [submission, adoption, consideration, publication]

/-- The latest timetable st. 1 and 2 allow (submission at 90 days, adoption at 30) meets every rule while the period
of consideration is at most 60 days. -/
theorem latest_honours (period : Nat) (h : period ≤ 60) :
    ∀ n ∈ budgetRules, Honours n period ⟨90, 30 + period, 30 + period, 30⟩ := by
  intro n hn
  simp only [budgetRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl
  · exact honours_rule.2 (Nat.le_refl _)
  · exact honours_rule.2 (Nat.le_refl _)
  · exact honours_rule.2 ⟨Nat.le_refl _, by show 30 + period ≤ 90; omega⟩
  · exact honours_rule.2 ⟨by show 30 + period ≤ 90; omega, Nat.le_refl _⟩

/-- **The budget calendar.** Even with submission on the last day st. 1 allows (90) and adoption on the last day st. 2
allows (30), a period of consideration of up to 60 days fits between them, so a month does. -/
theorem budget_compliable (period : Nat) (h : period ≤ 60) : JointlyCompliable budgetRules period :=
  jointly_of_all _ (latest_honours period h)

/-- The proposal cannot be submitted before the shortfall it answers appears, `s` days before the end of the year
(čl. 43: 'u slučaju ozbiljnog ili nepredviđenog manjka prihoda'). -/
def afterShortfall (s : Nat) : Norm Nat Timetable :=
  rule (statute "čl. 43") (fun _ => True) (fun _ t => t.submitted ≤ s)

/-- The reading **not** taken: were the day limits of čl. 41 st. 1–2 applied to an amendment of the budget (čl. 43),
an amendment would be possible exactly when the shortfall appears at least 90 days before the end of the year. -/
theorem amendment_literal_iff (s period : Nat) (h : period ≤ 60) :
    JointlyCompliable (afterShortfall s :: budgetRules) period ↔ 90 ≤ s := by
  constructor
  · rintro ⟨t, ht⟩
    have h1 : Honours (afterShortfall s) period t := ht (afterShortfall s)
      ⟨List.mem_cons_self .., by simp [afterShortfall, rule, Norm.applies]⟩
    have h2 : Honours submission period t := ht submission
      ⟨List.mem_cons_of_mem _ (List.mem_cons_self ..), by simp [submission, rule, Norm.applies]⟩
    have h1' : t.submitted ≤ s := h1
    have h2' : 90 ≤ t.submitted := h2
    omega
  · intro hs
    refine jointly_of_all ⟨90, 30 + period, 30 + period, 30⟩ ?_
    intro n hn
    rcases List.mem_cons.1 hn with rfl | hn
    · exact honours_rule.2 hs
    · exact latest_honours period h n hn

/-! ## The votes of the constituent peoples (čl. 33a st. 1–5) -/

/-- What each paragraph of čl. 33a says about the affirmative votes needed from a people with `n` deputies present:
st. 4 one ('od tri (3) do pet (5)'), st. 5 two ('od šest (6) do (8)'). -/
def st4 (n : Nat) : Option Nat := if 3 ≤ n ∧ n ≤ 5 then some 1 else none
def st5 (n : Nat) : Option Nat := if 6 ≤ n ∧ n ≤ 8 then some 2 else none

/-- St. 1 with the cap of st. 2: `v` votes are at least a third of `n`, or the three votes that always suffice. -/
def third (n v : Nat) : Prop := n ≤ 3 * v ∨ 3 ≤ v

/-- The votes needed: st. 4 or 5 where they speak, three above (st. 1 and 2). -/
def needed (n : Nat) : Nat := ((st4 n).or (st5 n)).getD 3

/-- **No overlap**: no number of deputies present falls under both st. 4 and st. 5. -/
theorem bands_disjoint (n : Nat) : st4 n = none ∨ st5 n = none := by
  unfold st4 st5
  by_cases h : 3 ≤ n ∧ n ≤ 5
  · right; rw [if_neg (by omega)]
  · left; rw [if_neg h]

/-- **No gap**: from three to eight one of them speaks. -/
theorem bands_cover (n : Nat) (h : 3 ≤ n ∧ n ≤ 8) : st4 n ≠ none ∨ st5 n ≠ none := by
  unfold st4 st5
  by_cases h5 : n ≤ 5
  · left; rw [if_pos ⟨h.1, h5⟩]; simp
  · right; rw [if_pos (by omega)]; simp

/-- From nine deputies present on, three is what st. 1 and 2 give: enough, and two are never a third. -/
theorem third_above (n : Nat) (h : 9 ≤ n) (v : Nat) : third n v ↔ needed n ≤ v := by
  have e : needed n = 3 := by
    unfold needed st4 st5; rw [if_neg (by omega), if_neg (by omega)]; rfl
  rw [e]; unfold third; omega

/-- The number needed never exceeds the deputies present, so a people's deputies can always give it. -/
theorem needed_le (n : Nat) (h : 3 ≤ n) : needed n ≤ n := by
  unfold needed st4 st5
  by_cases h5 : n ≤ 5
  · rw [if_pos ⟨h, h5⟩]; show 1 ≤ n; omega
  · by_cases h8 : n ≤ 8
    · rw [if_neg (by omega), if_pos (by omega)]; show 2 ≤ n; omega
    · rw [if_neg (by omega), if_neg (by omega)]; exact h

/-- Deputies by constituent people and the others (national minorities among them): those present, or those who vote
for a decision. -/
structure Deputies where
  bosniaks : Nat
  croats : Nat
  serbs : Nat
  others : Nat
  deriving DecidableEq, Repr

def Deputies.total (d : Deputies) : Nat := d.bosniaks + d.croats + d.serbs + d.others

/-- Only deputies present vote. -/
def onlyPresent : Norm Deputies Deputies :=
  rule (statute "čl. 33a st. 1") (fun _ => True)
    (fun p v => v.bosniaks ≤ p.bosniaks ∧ v.croats ≤ p.croats ∧ v.serbs ≤ p.serbs ∧ v.others ≤ p.others)

/-- čl. 33 st. 3: the Statute is changed by 'tročetvrtinsku većinu glasova od ukupnog broja izabranih zastupnika';
the Assembly has 31 deputies (čl. 23 st. 1). -/
def threeQuarters : Norm Deputies Deputies :=
  rule (statute "čl. 33 st. 3") (fun _ => True) (fun _ v => 3 * 31 ≤ 4 * v.total)

/-- čl. 33a st. 1–5: the affirmative votes needed from each constituent people. -/
def eachPeople : Norm Deputies Deputies :=
  rule (statute "čl. 33a st. 1") (fun _ => True)
    (fun p v => needed p.bosniaks ≤ v.bosniaks ∧ needed p.croats ≤ v.croats ∧ needed p.serbs ≤ v.serbs)

def voteRules : List (Norm Deputies Deputies) := [onlyPresent, threeQuarters, eachPeople]

/-- **The strictest vote.** A change of the Statute can meet every rule on the vote whenever 24 deputies are present,
three of each constituent people among them (below three st. 3 postpones the vote). -/
theorem vote_compliable (p : Deputies) (h : 24 ≤ p.total) (hb : 3 ≤ p.bosniaks) (hc : 3 ≤ p.croats)
    (hs : 3 ≤ p.serbs) : JointlyCompliable voteRules p := by
  refine jointly_of_all p ?_
  intro n hn
  simp only [voteRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl
  · exact honours_rule.2 ⟨Nat.le_refl _, Nat.le_refl _, Nat.le_refl _, Nat.le_refl _⟩
  · exact honours_rule.2 (by show 3 * 31 ≤ 4 * p.total; omega)
  · exact honours_rule.2 ⟨needed_le _ hb, needed_le _ hc, needed_le _ hs⟩

/-- The hypotheses are met by an Assembly of 31 deputies, two of them for the national minorities (čl. 23 st. 1). -/
example : JointlyCompliable voteRules ⟨12, 6, 11, 2⟩ :=
  vote_compliable _ (by decide) (by decide) (by decide) (by decide)

end BihLaw.Collective.BrckoStatute
