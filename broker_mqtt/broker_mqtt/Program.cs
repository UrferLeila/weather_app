using InfluxDB.Client;
using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;
using MQTTnet;
using MQTTnet.Server;
using System.Globalization;
using broker_mqtt;

class Program
{
    static async Task Main(string[] args)
    {
        string url = "http://localhost:8086";
        string token = "pcwbBxNRnTl918BJuzNMjGMNYBgVo7_XtRP8tb4v8HSWYX7Ueu3kRQYR04hgEXIZ40cWFNqVqLyURcjVE0Rt2A==";
        string bucket = "weather";
        string org = "cp-23leu";

        var builder = WebApplication.CreateBuilder(args);

        builder.Services.AddCors(options =>
        {
            options.AddPolicy("AllowAll",
                policy =>
                {
                    policy.AllowAnyOrigin()
                          .AllowAnyMethod()
                          .AllowAnyHeader();
                });
        });

        builder.Services.AddSingleton(sp => new InfluxDBClient(url, token));
        builder.Services.AddControllers();

        var app = builder.Build();

        app.UseCors("AllowAll");
        app.MapControllers();

        await app.StartAsync();
        Console.WriteLine("[API] Serveur Web REST démarré sur http://localhost:5000");

        using var influxClient = new InfluxDBClient(url, token);

        var mqttServerFactory = new MqttServerFactory();
        var mqttServerOptions = new MqttServerOptionsBuilder()
            .WithDefaultEndpoint()
            .Build();

        using var mqttServer = mqttServerFactory.CreateMqttServer(mqttServerOptions);

        var processor = new MeteoDataProcessor(TimeSpan.FromMinutes(10));

        processor.onAggregatedDataReady += (timestamp, sensorName, averageValue) =>
        {
            Console.WriteLine($"[AGRÉGATION 10 MIN] {timestamp:yyyy-MM-dd HH:mm:ss} | Capteur : {sensorName} -> Moyenne : {averageValue}");

            try
            {
                var utcTimestamp = DateTime.SpecifyKind(timestamp, DateTimeKind.Utc);

                var point = InfluxDB.Client.Writes.PointData.Measurement("meteo_station")
                    .Tag("sensor_name", sensorName)
                    .Field("value", averageValue)
                    .Timestamp(utcTimestamp, InfluxDB.Client.Api.Domain.WritePrecision.S);

                influxClient.GetWriteApi().WritePoint(point, bucket, org);
                Console.WriteLine($"[InfluxDB] Moyenne enregistrée avec succès : {sensorName} = {averageValue}");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[ERROR] Erreur lors de l'écriture : {ex.Message}");
            }
        };

        DateTime currentSimulationTimestamp = DateTime.UtcNow;

        mqttServer.InterceptingPublishAsync += async args =>
        {
            var topic = args.ApplicationMessage.Topic;
            var payloadUtf8 = args.ApplicationMessage.ConvertPayloadToString();
            var sensorName = topic.Split('/').Last();

            if (sensorName == "timestamp")
            {
                if (DateTime.TryParse(payloadUtf8, CultureInfo.InvariantCulture, DateTimeStyles.AdjustToUniversal | DateTimeStyles.AssumeUniversal, out DateTime parsedTime))
                {
                    currentSimulationTimestamp = parsedTime;
                }
                return;
            }

            Console.WriteLine($"[MQTT] [{currentSimulationTimestamp:yyyy-MM-dd HH:mm:ss}] Topic : {sensorName} -> Valeur : {payloadUtf8}");

            if (double.TryParse(payloadUtf8, NumberStyles.Any, CultureInfo.InvariantCulture, out double numericValue))
            {
                processor.ProcessIncomingValue(currentSimulationTimestamp, sensorName, numericValue);
            }
        };

        await mqttServer.StartAsync();
        Console.WriteLine("Serveur MQTT et agrégation démarrés ! Appuyez sur Entrée pour quitter.");

        Console.ReadLine();

        await mqttServer.StopAsync();
        await app.StopAsync();
    }
}