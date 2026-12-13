const widgetSuffixes = {
  'Widget',
  'Component',
  'Page',
  'View',
  'Tile',
  'Button',
  'Field',
  'Dialog',
  'Menu',
  'Card',
  'Bar',
};

const abstractSuffixes = {'Datasource', 'Repository', 'Usecase', 'Format'};

const immutableSuffixes = {
  'Entity',
  'Record',
  'Model',
  'Params',
  'State',
  'Event',
  'Failure',
  'Exception',
  'Controller',
  'Repository',
  'RepositoryImpl',
  'Datasource',
  'Route',
  'RouteConfig',
  'Navigator',
  'Dependencies',
  'Format',
  'Reader',
  'Listener',
  'Layout',
  'Painter',
  'Colors',
  'Settings',
  'Synthesizer',
};

/// What holds state and nothing else is a `Store`. The others do a job that
/// needs state, as playing notes does.
const mutableSuffixes = {'Store', 'Player', 'Channel', 'Bus', 'Routes'};
