using System;
using System.Collections.Generic;
using System.Linq;

namespace broker_mqtt
{
    public class MeteoDataProcessor
    {
        private readonly Dictionary<DateTime, Dictionary<string, List<double>>> _buffer = new();
        private readonly object _lock = new();
        private readonly TimeSpan _resolution;

        public event Action<DateTime, string, double> onAggregatedDataReady;

        public MeteoDataProcessor(TimeSpan resolution)
        {
            _resolution = resolution;
        }

        public void ProcessIncomingValue(DateTime rawTimestamp, string sensorName, double value)
        {
            DateTime bucketTime = new DateTime(
                (rawTimestamp.Ticks / _resolution.Ticks) * _resolution.Ticks,
                DateTimeKind.Utc
            );

            lock (_lock)
            {
                var completedBuckets = _buffer.Keys.Where(k => k < bucketTime).OrderBy(k => k).ToList();
                foreach (var oldTime in completedBuckets)
                {
                    foreach (var sensor in _buffer[oldTime])
                    {
                        if (sensor.Value.Count > 0)
                        {
                            double average = sensor.Value.Average();
                            onAggregatedDataReady?.Invoke(oldTime, sensor.Key, average);
                        }
                    }
                    _buffer.Remove(oldTime);
                }

                if (!_buffer.ContainsKey(bucketTime))
                {
                    _buffer[bucketTime] = new Dictionary<string, List<double>>();
                }

                if (!_buffer[bucketTime].ContainsKey(sensorName))
                {
                    _buffer[bucketTime][sensorName] = new List<double>();
                }

                _buffer[bucketTime][sensorName].Add(value);
            }
        }
    }
}