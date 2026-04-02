args@{
  drawpile,
  ...
}:

drawpile.override (args // {
  buildClientHeadless = true;
  buildClientGui = false;
  buildServerHeadless = true;
  buildServerGui = false;
})
