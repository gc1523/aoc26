import std/os/file
import std/os/path

fip(1) fun dict-insert(counts : list<(int,int)>, n : int) : list<(int,int)>
  match counts
    Nil -> [(n, 1)]
    Cons((k, c), rest) ->
      if k == n then Cons((k, c + 1), rest)
      else Cons((k, c), dict-insert(rest, n))

fip(1) fun insert((pk, pc) : (int,int), xs : list<(int,int)>) : list<(int,int)>
    match xs
      Nil -> Cons((pk, pc), Nil)
      Cons((xk, xc), rest)
        | pc >= xc -> Cons((pk, pc), Cons((xk, xc), rest))
        | True     -> Cons((xk, xc), insert((pk, pc), rest))

fun sort-by-value(xs : list<(int,int)>) : list<(int,int)>
  xs.foldl([], fn(acc, p) insert(p, acc))

pub fun main()
  val nums = read-text-file("nums.txt".path)
    .lines
    .filter-map(fn(l) l.trim.parse-int)

  val counts = nums.foldl([], dict-insert).sort-by-value
  val top3   = counts.take(3)
  val bottom3    = counts.reverse.take(3)
  counts.foreach fn((n, c))
    println(n.show ++ " appears " ++ c.show ++ " times")

  println(top3.map(fst).foldl(1, (*)))
  println(bottom3.map(fst).foldl(1, (*)))
  