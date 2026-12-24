// Study blocks in a three-column summary: one counter for all of them,
// references to their labels, a proof with its square.
#import "../../lib.typ": *
#show: summary.with(title: "Theorems", columns: 3, numbering: "1.1")
= Basics
#definition(title: "Basis")[A family $(v_1, dots, v_n)$ is a basis of $V$ if it is
  linearly independent and spans $V$.] <basis>
#lorem(20)
#theorem(title: "Rank–nullity")[$dim V = dim ker f + dim im f$.] <rank>
#proof[Extend a basis of $ker f$ to a basis of $V$; the images of the new
  vectors are a basis of $im f$.]
#lemma[Every subfamily of an independent family is independent.]
#example[The unit vectors $e_1, dots, e_n$ are a basis of $K^n$ (@basis).]
By @rank and @basis, #lorem(30)
