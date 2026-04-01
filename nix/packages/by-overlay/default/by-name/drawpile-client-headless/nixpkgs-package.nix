args@{
  drawpile-headless,
  ...
}:

drawpile-headless.override (args // {
  buildClient = true;
  buildClientHeadless = true;
  buildClientGui = false;
  buildServer = false;
  buildExtraTools = false;
})
