using Microsoft.AspNetCore.Mvc;
using InfluxDB.Client;

namespace broker_mqtt.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class MeteoController : ControllerBase
    {
        private readonly InfluxDBClient _influxClient;
        private readonly string _org = "cp-23leu";
        private readonly string _bucket = "weather";

        public MeteoController(InfluxDBClient influxClient)
        {
            _influxClient = influxClient;
        }

        [HttpGet("{sensorName}")]
        public async Task<IActionResult> GetSensorHistory(string sensorName)
        {
            string fluxQuery = $"""
                from(bucket: "{_bucket}")
                  |> range(start: 2024-01-01T00:00:00Z)
                  |> filter(fn: (r) => r["_measurement"] == "meteo_station")
                  |> filter(fn: (r) => r["sensor_name"] == "{sensorName}")
                  |> filter(fn: (r) => r["_field"] == "value")
                  |> sort(columns: ["_time"], desc: true)
                """;

            try
            {
                var tables = await _influxClient.GetQueryApi().QueryAsync(fluxQuery, _org);

                var records = tables.SelectMany(t => t.Records)
                    .Select(r => new {
                        Time = r.GetTime()?.ToDateTimeUtc(),
                        Value = r.GetValue(),
                        Sensor = sensorName
                    })
                    .ToList();

                return Ok(records);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = $"Erreur lors de la lecture d'InfluxDB : {ex.Message}" });
            }
        }
    }
}