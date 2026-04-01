args@{
  drawpile,
  ...
}:

drawpile.override (args // {
  buildClient = true;
  buildClientHeadless = true;
  buildClientGui = true;
  buildServer = true;
  buildServerHeadless = true;
  buildServerGui = true;
  buildExtraTools = true;
})
