# One clear job for each file

The owner asked for this in place of a hard limit on length.

- `tools/check_static.py`: a file that does not say at the top what it is for is an error. A file over
  600 lines is a note in the output and stops nothing.
- `Core/Core.lua` and `Core/Entry.lua` got the comment they lacked. No code changed.
