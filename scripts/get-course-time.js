const courses = require('./pluralsight-humble-bundle.json');

function msToTime(seconds) {
  var numyears = Math.floor(seconds / 31536000);
  var numdays = Math.floor((seconds % 31536000) / 86400);
  var numhours = Math.floor(((seconds % 31536000) % 86400) / 3600);
  var numminutes = Math.floor((((seconds % 31536000) % 86400) % 3600) / 60);
  var numseconds = (((seconds % 31536000) % 86400) % 3600) % 60;
  return (
    // numyears +
    // ' years ' +
    // numdays +
    // ' days ' +
    numhours + ' hours ' + numminutes + ' minutes '
    // numseconds +
    // ' seconds'
  );
}

// Get total course time
const p = courses.collection.reduce((pv, cv) => {
  const [durationInMs] = cv.course.duration.match(/\d+/g);

  return pv + Number(durationInMs);
}, 0);

console.table(msToTime(p));
